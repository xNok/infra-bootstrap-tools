#!/bin/sh
set -eu

CTRL_ADDR="openziti-ziti-controller-client.openziti.svc.cluster.local:1280"

# Wait for OpenZiti controller API to be reachable
echo "Waiting for OpenZiti controller API to be reachable..."
until curl -sk "https://$${CTRL_ADDR}/edge/client/v1/version" > /dev/null 2>&1; do
    echo "Controller not ready. Retrying in 5 seconds..."
    sleep 5
done
echo "Controller is ready."

echo "Logging into Ziti Controller..."
ziti edge login "$${CTRL_ADDR}" -u "$$ZITI_ADMIN_USER" -p "$$ZITI_ADMIN_PASS" -y

# Wait for ziti-router identity to exist (created asynchronously by ziti-router-enroll)
echo "Waiting for ziti-router identity to exist..."
attempt=0
until ziti edge list identities 'name="ziti-router"' 2>/dev/null | grep -q "ziti-router"; do
    attempt=$$((attempt + 1))
    if [ "$$attempt" -ge 60 ]; then
        echo "Timed out waiting for ziti-router identity." >&2
        exit 1
    fi
    echo "ziti-router identity not ready yet. Retrying in 5 seconds..."
    sleep 5
done
echo "ziti-router identity is present."

# 1. Create intercept.v1 config
if ! ziti edge list configs 'name="kyverno-ui-intercept"' | grep -q "kyverno-ui-intercept"; then
    echo "Creating intercept.v1 config kyverno-ui-intercept..."
    ziti edge create config "kyverno-ui-intercept" intercept.v1 '{"protocols":["tcp"],"addresses":["kyverno.ziti"],"portRanges":[{"low":80,"high":80}]}'
else
    echo "Config kyverno-ui-intercept already exists."
fi

# 2. Create host.v1 config
if ! ziti edge list configs 'name="kyverno-ui-host"' | grep -q "kyverno-ui-host"; then
    echo "Creating host.v1 config kyverno-ui-host..."
    ziti edge create config "kyverno-ui-host" host.v1 '{"protocol":"tcp","address":"policy-reporter-ui.kyverno.svc.cluster.local","port":8080}'
else
    echo "Config kyverno-ui-host already exists."
fi

# 3. Create OpenZiti service
if ! ziti edge list services 'name="kyverno-ui"' | grep -q "kyverno-ui"; then
    echo "Creating service kyverno-ui..."
    ziti edge create service "kyverno-ui" --configs "kyverno-ui-intercept,kyverno-ui-host"
else
    echo "Service kyverno-ui already exists."
fi

# 4. Create Bind service-policy for ziti-router
if ! ziti edge list service-policies 'name="kyverno-ui-bind"' | grep -q "kyverno-ui-bind"; then
    echo "Creating Bind service-policy kyverno-ui-bind..."
    ziti edge create service-policy "kyverno-ui-bind" Bind \
        --service-roles "@kyverno-ui" \
        --identity-roles "@ziti-router"
else
    echo "Service policy kyverno-ui-bind already exists."
fi

# 5. Create Dial service-policy for clients
if ! ziti edge list service-policies 'name="kyverno-ui-dial"' | grep -q "kyverno-ui-dial"; then
    echo "Creating Dial service-policy kyverno-ui-dial..."
    ziti edge create service-policy "kyverno-ui-dial" Dial \
        --service-roles "@kyverno-ui" \
        --identity-roles "#kyverno-ui-clients"
else
    echo "Service policy kyverno-ui-dial already exists."
fi

# 6. Create service-edge-router-policy
if ! ziti edge list service-edge-router-policies 'name="kyverno-ui-serp"' | grep -q "kyverno-ui-serp"; then
    echo "Creating service-edge-router-policy kyverno-ui-serp..."
    ziti edge create service-edge-router-policy "kyverno-ui-serp" \
        --service-roles "@kyverno-ui" \
        --edge-router-roles "#all"
else
    echo "Service edge router policy kyverno-ui-serp already exists."
fi

# 7. Create edge-router-policy
if ! ziti edge list edge-router-policies 'name="kyverno-ui-erp"' | grep -q "kyverno-ui-erp"; then
    echo "Creating edge-router-policy kyverno-ui-erp..."
    ziti edge create edge-router-policy "kyverno-ui-erp" \
        --identity-roles "#kyverno-ui-clients" \
        --edge-router-roles "#all"
else
    echo "Edge router policy kyverno-ui-erp already exists."
fi

echo "Successfully exposed Kyverno UI (policy-reporter-ui) on OpenZiti as kyverno.ziti:80."
