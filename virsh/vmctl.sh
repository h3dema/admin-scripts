#!/bin/bash

# Simple VM control utility using virsh
# Commands:
#   who                 - list all defined VMs
#   which               - list all running VMs
#   run <vm>            - start VM
#   stop <vm>           - graceful shutdown
#   force <vm>          - forced power off
#   address             - list IP addresses of all VMs

# Function: list all VMs
who_vms() {
    virsh list --all
}

# Function: list running VMs
which_running() {
    virsh list
}

# Function: start VM
run_vm() {
    if [ -z "$1" ]; then
        echo "Usage: $0 run <vm>"
        exit 1
    fi
    virsh start "$1"
}

# Function: stop VM (graceful shutdown)
stop_vm() {
    if [ -z "$1" ]; then
        echo "Usage: $0 stop <vm>"
        exit 1
    fi
    virsh shutdown "$1"
}

# Function: force stop VM (destroy)
force_vm() {
    if [ -z "$1" ]; then
        echo "Usage: $0 force <vm>"
        exit 1
    fi
    virsh destroy "$1"
}

# Function: list IP addresses for all VMs
list_addresses() {
    # Get VM names
    vm_list=$(virsh list --all --name | sed '/^$/d')

    echo -e "VM NAME\t\tIP ADDRESSES"
    echo "--------------------------------------------"

    for vm in $vm_list; do
        # Try to get IPs via guest agent
        ips=$(virsh domifaddr "$vm" --source agent 2>/dev/null | awk '/ipv4/ {print $4}')

        # If guest agent fails, fall back to DHCP lease lookup
        if [ -z "$ips" ]; then
            # Get the network name(s) attached to the VM
            networks=$(virsh domiflist "$vm" | awk 'NR>2 {print $3}')

            for net in $networks; do
                lease_ip=$(virsh net-dhcp-leases "$net" 2>/dev/null | grep "$(virsh domiflist "$vm" | awk 'NR>2 {print $5}')" | awk '{print $5}')
                if [ -n "$lease_ip" ]; then
                    ips="$ips $lease_ip"
                fi
            done
        fi

        # Output
        if [ -z "$ips" ]; then
            echo -e "$vm\t\t(no IP found)"
        else
            echo -e "$vm\t\t$ips"
        fi
    done
}

list_spice_ports() {
for vm in $(virsh list --all --name); do
    port=$(virsh dumpxml "$vm" | xpath -q -e "string(//graphics[@type='spice']/@port)")
    echo "$vm -> SPICE port: $port"
done
}


list_vnc_ports() {
for vm in $(virsh list --all --name); do
    port=$(virsh dumpxml "$vm" | xpath -q -e "string(//graphics[@type='vnc']/@port)")
    echo "$vm -> VNC port: $port"
done
}


# Main dispatcher
case "$1" in
    who)
        who_vms
        ;;
    which)
        which_running
        ;;
    run)
        run_vm "$2"
        ;;
    stop)
        stop_vm "$2"
        ;;
    force)
        force_vm "$2"
        ;;
    address)
        list_addresses
        ;;
    spice)
        list_spice_ports
        ;;
    vnc)
        list_vnc_ports
        ;;
    *)
        echo "Usage: $0 {who|which|run <vm>|stop <vm>|force <vm>|address|spice|vnc}"
        exit 1
        ;;
esac
