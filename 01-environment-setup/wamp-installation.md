# WAMP Installation Guide

## Introduction

WAMP (Windows, Apache, MySQL, PHP) is a popular local development environment for Windows users. This guide will walk you through the installation and initial configuration process.

## System Requirements

- Windows 7 SP1 or later (Windows 10/11 recommended)
- At least 2GB of RAM
- 1GB of free disk space
- Administrator privileges
- Visual C++ Redistributable packages

## Download WAMP

1. Visit the official WAMP website: [https://www.wampserver.com](https://www.wampserver.com)
2. Click on "WAMPSERVER 64 BITS" or "WAMPSERVER 32 BITS" depending on your system
3. Download the latest stable version

## Installation Steps

### Step 1: Install Visual C++ Redistributables

Before installing WAMP, ensure you have the required Visual C++ Redistributables:

- Download from Microsoft's official website
- Install both x86 and x64 versions
- Restart your computer if prompted

### Step 2: Run the WAMP Installer

1. Locate the downloaded WAMP installer file
2. Right-click and select "Run as administrator"
3. Follow the installation wizard:
   - Accept the license agreement
   - Choose installation directory (default: `C:\wamp64`)
   - Select default browser
   - Select default text editor

### Step 3: Complete Installation

1. Wait for the installation to complete
2. When prompted, allow Apache and MySQL through the firewall
3. Launch WAMP from the Start menu

## Initial Configuration

### Starting WAMP

1. Click the WAMP icon in the system tray
2. Wait for the icon to turn green (indicates all services are running)
3. Colors meaning:
   - **Red**: All services stopped
   - **Orange**: Some services running
   - **Green**: All services running

### Testing the Installation

1. Open your web browser
2. Navigate to `http://localhost`
3. You should see the WAMP Server homepage

### Accessing phpMyAdmin

1. From the WAMP menu, select "phpMyAdmin"
2. Or navigate to `http://localhost/phpmyadmin`
3. Default credentials:
   - Username: `root`
   - Password: (leave empty)

## Default Ports

- **Apache**: 80 (HTTP), 443 (HTTPS)
- **MySQL**: 3306

## Project Directory

Your web projects should be placed in:
```
C:\wamp64\www\
```

## Next Steps

- [MySQL Configuration](mysql-configuration.md)
- [Troubleshooting Common Issues](troubleshooting.md)
- [Creating Your First Database](../02-mysql-basics/database-creation.md)

## Additional Resources

- [Official WAMP Documentation](https://www.wampserver.com/en/)
- [Apache Documentation](https://httpd.apache.org/docs/)
- [MySQL Documentation](https://dev.mysql.com/doc/)
