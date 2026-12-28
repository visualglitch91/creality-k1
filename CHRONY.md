# Setup for the Creality K1

## Install the Helper Script

Follow the instructions here https://guilouz.github.io/Creality-Helper-Script-Wiki/

## Configuring Chrony with Brazilian NTP Servers

#### 1. Create the `chrony.conf` File

Create the file `/usr/data/opt/etc/chrony/chrony.conf`. Below is an example configuration for Brazilian NTP servers (modify as needed):

```conf
# Use public NTP servers from the pool.ntp.org project.
# pool pool.ntp.org iburst
server a.st1.ntp.br iburst
server b.st1.ntp.br iburst
server c.st1.ntp.br iburst
server d.st1.ntp.br iburst
server gps.ntp.br iburst

# Record the rate at which the system clock gains/losses time.
driftfile /var/lib/chrony/drift

ntsdumpdir /var/lib/chrony

# Allow the system clock to be stepped in the first three updates
# if its offset is larger than 1 second.
makestep 1.0 3

# Enable kernel synchronization of the real-time clock (RTC).
rtcsync
```

#### 2. Copy the Init Script

Copy the startup script to the appropriate directory:
```bash
cp /usr/data/opt/etc/init.d/S06chronyd /etc/init.d/S06chronyd
```

#### 3. Start the Chrony Service

Start the `chronyd` service:
```bash
/etc/init.d/S06chronyd start
```