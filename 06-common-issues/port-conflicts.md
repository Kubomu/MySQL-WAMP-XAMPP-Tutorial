# Port Conflicts Resolution Guide

## Introduction

Port conflicts are one of the most common issues when running WAMP/XAMPP. This guide helps you identify and resolve port conflicts for Apache, MySQL, and other services.

## Understanding Port Conflicts

A port conflict occurs when two programs try to use the same network port. Since only one program can listen on a port at a time, the second program fails to start.

**Common Ports**:
- **Apache**: 80 (HTTP), 443 (HTTPS)
- **MySQL**: 3306
- **FileZilla (XAMPP)**: 21 (FTP)
- **Mercury (XAMPP)**: 25 (SMTP)

## Apache Port 80 Conflicts

### Identifying What's Using Port 80

**Windows**:
```cmd
netstat -ano | findstr :80
```

**Linux/Mac**:
```bash
sudo lsof -i :80
```

### Common Causes

1. **Skype**: Uses ports 80 and 443
2. **IIS (Internet Information Services)**: Windows web server
3. **Other web servers**: nginx, etc.
4. **System services**: Windows HTTP service
5. **Other WAMP/XAMPP instances**

### Solution 1: Stop Conflicting Service

#### Stop Skype from Using Port 80

1. Open Skype
2. Tools → Options → Advanced → Connection
3. Uncheck "Use port 80 and 443 for additional incoming connections"
4. Restart Skype
5. Try starting Apache again

#### Stop IIS

**Windows 10/11**:
1. Press Win + R
2. Type `services.msc`
3. Find "World Wide Web Publishing Service"
4. Right-click → Stop
5. Right-click → Properties → Startup type: Disabled

**Command Line**:
```cmd
# Stop IIS
net stop was /y

# Disable IIS
sc config w3svc start= disabled
```

#### Stop SQL Server Reporting Services

If SQL Server is installed:
```cmd
net stop "SQL Server Reporting Services"
```

### Solution 2: Change Apache Port

#### Using WAMP

1. Left-click WAMP icon (system tray)
2. Apache → httpd.conf
3. Find `Listen 80`
4. Change to `Listen 8080`
5. Find `ServerName localhost:80`
6. Change to `ServerName localhost:8080`
7. Save file
8. Restart Apache
9. Access via `http://localhost:8080`

#### Using XAMPP Control Panel

1. Open XAMPP Control Panel
2. Click "Config" next to Apache
3. Select "Apache (httpd.conf)"
4. Find `Listen 80`
5. Change to `Listen 8080`
6. Find `ServerName localhost:80`
7. Change to `ServerName localhost:8080`
8. Save file
9. Restart Apache
10. Access via `http://localhost:8080`

#### Manual Edit

**WAMP**:
```
C:\wamp64\bin\apache\apache[version]\conf\httpd.conf
```

**XAMPP**:
```
C:\xampp\apache\conf\httpd.conf
```

**Changes needed**:
```apache
# Find and change
Listen 80
# To
Listen 8080

# Find and change
ServerName localhost:80
# To
ServerName localhost:8080
```

### Solution 3: Use Different Port for HTTPS

#### Edit httpd-ssl.conf

**WAMP**:
```
C:\wamp64\bin\apache\apache[version]\conf\extra\httpd-ssl.conf
```

**XAMPP**:
```
C:\xampp\apache\conf\extra\httpd-ssl.conf
```

**Change**:
```apache
Listen 443
# To
Listen 4443

<VirtualHost _default_:443>
# To
<VirtualHost _default_:4443>
```

## MySQL Port 3306 Conflicts

### Identifying What's Using Port 3306

**Windows**:
```cmd
netstat -ano | findstr :3306
```

**Linux/Mac**:
```bash
sudo lsof -i :3306
```

### Common Causes

1. **Another MySQL instance**: System MySQL, WAMP/XAMPP
2. **MariaDB**: Compatible database server
3. **Other database services**

### Solution 1: Stop Conflicting MySQL Service

**Windows Services**:
```cmd
# List MySQL services
sc query type= service state= all | findstr MySQL

# Stop service
net stop MySQL80

# Or
net stop wampmysqld64
```

**Disable auto-start**:
1. Win + R → `services.msc`
2. Find MySQL service
3. Right-click → Properties
4. Startup type: Disabled

### Solution 2: Change MySQL Port

#### Using Configuration File

**WAMP**:
```
C:\wamp64\bin\mysql\mysql[version]\my.ini
```

**XAMPP**:
```
C:\xampp\mysql\bin\my.ini
```

**Changes**:
```ini
[mysqld]
port = 3307

[client]
port = 3307
```

#### Update Connection Strings

After changing port, update your applications:

**PHP**:
```php
// Before
$conn = new mysqli("localhost", "root", "", "mydb");

// After
$conn = new mysqli("localhost:3307", "root", "", "mydb");
```

**phpMyAdmin** - Edit config.inc.php:
```php
$cfg['Servers'][$i]['host'] = 'localhost:3307';
```

### Solution 3: Use Different MySQL Installation

Choose which MySQL to use:
- Keep only one installation
- Or run them on different ports
- Or use one for development, one for production

## FileZilla FTP Port 21 (XAMPP)

### Check Port 21

```cmd
netstat -ano | findstr :21
```

### Change FTP Port

1. Open XAMPP Control Panel
2. Click "Config" next to FileZilla
3. Edit FileZilla configuration
4. Change port from 21 to 2121 or another port
5. Save and restart FileZilla

## Mercury Mail Port 25 (XAMPP)

### Check Port 25

```cmd
netstat -ano | findstr :25
```

### Change SMTP Port

1. Open XAMPP Control Panel
2. Click "Config" next to Mercury
3. Edit Mercury configuration
4. Change SMTP port from 25 to 2525
5. Save and restart Mercury

## Verifying Port Changes

### Check if Port is Free

**Windows**:
```cmd
netstat -ano | findstr :8080
# Empty output means port is free
```

**Linux/Mac**:
```bash
sudo lsof -i :8080
# No output means port is free
```

### Test Apache

```bash
# Check if Apache is listening
netstat -ano | findstr :8080

# Access in browser
http://localhost:8080
```

### Test MySQL

```bash
# Check if MySQL is listening
netstat -ano | findstr :3307

# Test connection
mysql -h localhost -P 3307 -u root -p
```

## Troubleshooting

### Apache Still Won't Start

1. **Check error logs**:
   - WAMP: `C:\wamp64\logs\apache_error.log`
   - XAMPP: `C:\xampp\apache\logs\error.log`

2. **Common issues**:
   ```
   - Syntax error in httpd.conf
   - Missing SSL certificate files
   - Permissions issues
   - Firewall blocking
   ```

3. **Test configuration**:
   ```cmd
   # WAMP
   C:\wamp64\bin\apache\apache[version]\bin\httpd.exe -t

   # XAMPP
   C:\xampp\apache\bin\httpd.exe -t
   ```

### MySQL Still Won't Start

1. **Check error logs**:
   - WAMP: `C:\wamp64\logs\mysql.log`
   - XAMPP: `C:\xampp\mysql\data\mysql_error.log`

2. **Common issues**:
   ```
   - InnoDB corruption
   - Wrong port in configuration
   - Missing data files
   - Permissions issues
   ```

3. **Try starting manually**:
   ```cmd
   # Navigate to MySQL bin directory
   mysqld --console
   # Watch for errors
   ```

### Can't Connect After Port Change

1. **Update all connection strings** in:
   - PHP files
   - Configuration files
   - phpMyAdmin config
   - Application config

2. **Clear browser cache**

3. **Restart all services**

## Prevention

### 1. Check Ports Before Installing

```cmd
# Windows
netstat -ano | findstr :80
netstat -ano | findstr :3306

# If ports are free, proceed with installation
```

### 2. Use Non-Standard Ports

Consider using non-standard ports from the start:
- Apache: 8080, 8888
- MySQL: 3307, 3308
- Reduces conflicts

### 3. Stop Unused Services

```cmd
# Disable services you don't use
sc config ServiceName start= disabled
```

### 4. Document Your Configuration

Keep a note of:
- Which ports you're using
- Any services using standard ports
- Configuration changes made

## Quick Reference

### Default Ports

| Service | Default Port | Alternative |
|---------|--------------|-------------|
| Apache HTTP | 80 | 8080, 8888 |
| Apache HTTPS | 443 | 4443, 8443 |
| MySQL | 3306 | 3307, 3308 |
| FileZilla FTP | 21 | 2121 |
| Mercury SMTP | 25 | 2525 |

### Configuration Files

| Software | File | Location |
|----------|------|----------|
| WAMP Apache | httpd.conf | C:\wamp64\bin\apache\apache[version]\conf\ |
| WAMP MySQL | my.ini | C:\wamp64\bin\mysql\mysql[version]\ |
| XAMPP Apache | httpd.conf | C:\xampp\apache\conf\ |
| XAMPP MySQL | my.ini | C:\xampp\mysql\bin\ |

### Useful Commands

```cmd
# Find what's using a port (Windows)
netstat -ano | findstr :[PORT]

# Find process by PID
tasklist | findstr [PID]

# Kill process by PID
taskkill /F /PID [PID]

# Check if service is running
sc query [ServiceName]

# Stop service
net stop [ServiceName]

# Start service
net start [ServiceName]
```

## Next Steps

- [Connection Errors](connection-errors.md)
- [Migration Between Stacks](migration-between-stacks.md)
- [Troubleshooting Guide](../01-environment-setup/troubleshooting.md)

## Additional Resources

- [Apache Documentation - Binding](https://httpd.apache.org/docs/2.4/bind.html)
- [MySQL Documentation - Server Options](https://dev.mysql.com/doc/refman/8.0/en/server-options.html)
- [Windows netstat Command](https://docs.microsoft.com/en-us/windows-server/administration/windows-commands/netstat)
