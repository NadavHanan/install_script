# Validate the complete device tree, including mounted children and active mappings.
check_disk() {
    lsblk --tree --json --bytes --paths --output PATH,TYPE,TRAN,RM,RO,SIZE,MOUNTPOINTS,SERIAL "$1" |
        jq -er --arg disk "$1" '
          .blockdevices | select(length == 1) | .[0] |
          select(.path == $disk and .type == "disk" and .tran != "usb"
                 and (.rm | not) and (.ro | not) and .size >= 32*1024*1024*1024) |
          select(all(recurse(.children[]?);
              (.type == "disk" or .type == "part") and
              all(.mountpoints[]?; . == null))) |
          [.path,.size,.serial] | @json'
}
