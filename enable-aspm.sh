#!/bin/bash
# Force ASPM L1 on links that advertise it but have it disabled.
# Order: endpoints first, then their upstream root ports.
set -u

DEVICES=(
  "04:00.0"   # Marvell 88SE9215 SATA
  "03:00.0"   # Realtek RTL8111 NIC
  "00:1d.0"   # Root port (upstream of one of the above)
  "00:1c.3"   # Root port (upstream of one of the above)
)

for dev in "${DEVICES[@]}"; do
  if lspci -s "$dev" >/dev/null 2>&1 && [ -n "$(lspci -s "$dev")" ]; then
    # LnkCtl = PCIe cap + 0x10; bits[1:0] = ASPM control, 0x2 = L1 only
    setpci -s "$dev" CAP_EXP+0x10.B=0x02:0x03
    echo "ASPM L1 set on $dev"
  else
    echo "Device $dev not found, skipping"
  fi
done
