#!/usr/bin/env bash
# Quick local install for cachy-doctor (no root needed).
#  - CLI    -> ~/.local/bin/cachy-doctor
#  - widget -> installed via kpackagetool6 (KDE Plasma 6)
set -eu

here="$(cd "$(dirname "$0")" && pwd)"

# --- CLI -------------------------------------------------------------------
mkdir -p "$HOME/.local/bin"
install -m755 "$here/cachy-doctor" "$HOME/.local/bin/cachy-doctor"
echo "✔ installed cachy-doctor -> ~/.local/bin/cachy-doctor"
case ":$PATH:" in
  *":$HOME/.local/bin:"*) ;;
  *) echo "  ! ~/.local/bin is not on your PATH. Add it to use 'cachy-doctor'." ;;
esac

# --- Plasma widget ---------------------------------------------------------
if command -v kpackagetool6 >/dev/null 2>&1; then
  if kpackagetool6 --type Plasma/Applet --list 2>/dev/null | grep -q org.kde.plasma.cachydoctor; then
    kpackagetool6 --type Plasma/Applet --upgrade "$here/plasmoid" && \
      echo "✔ upgraded the CachyOS Doctor panel widget"
  else
    kpackagetool6 --type Plasma/Applet --install "$here/plasmoid" && \
      echo "✔ installed the CachyOS Doctor panel widget"
  fi
  echo "  → Right-click your panel → Add Widgets → 'CachyOS Doctor'"
else
  echo "i kpackagetool6 not found, skipping the panel widget (KDE Plasma 6 only)."
fi

echo
echo "Done. Run:  cachy-doctor"
