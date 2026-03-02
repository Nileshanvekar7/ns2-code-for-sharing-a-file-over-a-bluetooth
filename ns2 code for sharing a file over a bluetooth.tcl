# Create simulator
set ns [new Simulator]

# Trace file
set tracefile [open bluetooth.tr w]
$ns trace-all $tracefile

# Define finish procedure
proc finish {} {
    global ns tracefile
    $ns flush-trace
    close $tracefile
    exec nam bluetoothNilesh.nam &
    exit 0
}

# Create wireless channel
set chan [new Channel/WirelessChannel]

# Configure nodes (Bluetooth-like setup)
$ns node-config \
    -adhocRouting DSDV \
    -llType LL \
    -macType Mac/802_11 \
    -ifqType Queue/DropTail/PriQueue \
    -ifqLen 50 \
    -antType Antenna/OmniAntenna \
    -propType Propagation/TwoRayGround \
    -phyType Phy/WirelessPhy \
    -channel $chan \
    -topoInstance [new Topography] \
    -agentTrace ON \
    -routerTrace ON \
    -macTrace ON

# Create nodes
set n0 [$ns node]
set n1 [$ns node]

# Set positions (within 10m range)
$n0 set X_ 50
$n0 set Y_ 50
$n0 set Z_ 0

$n1 set X_ 55
$n1 set Y_ 50
$n1 set Z_ 0

# Limit transmission range to simulate Bluetooth (~10m)
Phy/WirelessPhy set RXThresh_ 3.652e-10
Phy/WirelessPhy set CSThresh_ 1.559e-11
Phy/WirelessPhy set bandwidth_ 1Mb   ;# Bluetooth speed approx

# TCP Agent
set tcp [new Agent/TCP]
$ns attach-agent $n0 $tcp

set sink [new Agent/TCPSink]
$ns attach-agent $n1 $sink

$ns connect $tcp $sink

# FTP Application (File Transfer)
set ftp [new Application/FTP]
$ftp attach-agent $tcp

# Start file transfer
$ns at 1.0 "$ftp start"
$ns at 8.0 "$ftp stop"
$ns at 10.0 "finish"

# Run simulation
$ns run


//////////////////////////////////////

awk '{
 if ($1 == "r" && $4 == "1") {
   bytes += $6
 }
}
END {
 print "Total Bytes Received:", bytes
 print "Transfer Speed (Mbps):", (bytes*8)/(7*1000000)
}' bluetooth_Nilesh.tr


