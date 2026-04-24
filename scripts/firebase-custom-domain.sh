#!/usr/bin/env bash
# =============================================================================
# firebase-custom-domain.sh – Link a custom domain to Firebase Hosting
# =============================================================================
# Prerequisites: Firebase CLI installed, authenticated, project selected.
# =============================================================================
set -euo pipefail

DOMAIN="${1:-}"

if [ -z "$DOMAIN" ]; then
  echo "Usage: ./firebase-custom-domain.sh yourdomain.com"
  exit 1
fi

echo "═══════════════════════════════════════════════════"
echo "  Firebase Custom Domain Setup: $DOMAIN"
echo "═══════════════════════════════════════════════════"
echo ""
echo "Step 1: Add the custom domain in Firebase Console"
echo "  → https://console.firebase.google.com"
echo "  → Hosting → Add custom domain → Enter: $DOMAIN"
echo ""
echo "Step 2: Update your DNS records"
echo ""
echo "  ┌─────────┬────────────────────────┬─────────────────────────────────┐"
echo "  │ Type    │ Name                   │ Value                           │"
echo "  ├─────────┼────────────────────────┼─────────────────────────────────┤"
echo "  │ A       │ @                      │ 151.101.1.195                   │"
echo "  │ A       │ @                      │ 151.101.65.195                  │"
echo "  │ CNAME   │ www                    │ $DOMAIN                         │"
echo "  │ TXT     │ _acme-challenge        │ (provided by Firebase Console)  │"
echo "  └─────────┴────────────────────────┴─────────────────────────────────┘"
echo ""
echo "  ⚠  The actual A record IPs are shown in the Firebase Console."
echo "     The ones above are examples. Always use the values Firebase gives you."
echo ""
echo "Step 3: Wait for SSL provisioning (can take up to 24 hours)"
echo ""
echo "Step 4: Verify deployment"
echo "  firebase hosting:channel:deploy live"
echo "  curl -I https://$DOMAIN"
echo ""
echo "═══════════════════════════════════════════════════"
echo "  Tip: For apex + www, add both domains in Firebase."
echo "═══════════════════════════════════════════════════"
