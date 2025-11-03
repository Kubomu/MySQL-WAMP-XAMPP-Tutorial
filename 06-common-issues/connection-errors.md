# Connection Errors Resolution Guide

## Introduction

Database connection errors are common issues when working with MySQL. This comprehensive guide helps you diagnose and resolve various connection problems.

## Common Error Messages

### 1. Can't connect to MySQL server on 'localhost'

**Error Code**: 2003

**Causes**:
- MySQL service not running
- Wrong host/port
- Firewall blocking connection
- MySQL not listening on expected interface

**Solutions**:

#### Check MySQL Service Status

**WAMP**:
- Check WAMP icon color (should be green)
- Left-click icon → MySQL → Service administration → Start/Resume Service

**XAMPP**:
- Open XAMPP Control Panel
- Check if MySQL shows "Running"
- Click "Start" if not running

**Windows Services**:
```cmd
# Check status
sc query wampmysqld64
# or
sc query mysql

# Start service
net start wampmysqld64
```

#### Verify Connection Parameters

```php
// Test connection
$host = 'localhost';  // or '127.0.0.1'
$port = 3306;
$user = 'root';
$pass = '';  // default is empty
$db = 'test';

$conn = new mysqli($host, $user, $pass, $db, $port);

if ($conn->connect_error) {
    die("Connection failed: " . $conn->connect_error);
}
echo "Connected successfully";
```

#### Try 127.0.0.1 Instead of localhost

```php
// Sometimes this works better
$conn = new mysqli("127.0.0.1", "root", "", "mydb");
```

### 2. Access denied for user 'root'@'localhost'

**Error Code**: 1045

**Causes**:
- Wrong password
- User doesn't exist
- Insufficient privileges
- Password recently changed

**Solutions**:

#### Reset Root Password

**Method 1: Using mysqladmin**:
```cmd
cd C:\wamp64\bin\mysql\mysql[version]\bin
mysqladmin -u root password "newpassword"
```

**Method 2: Using MySQL command line**:
```cmd
# Stop MySQL
net stop wampmysqld64

# Start without grant tables
mysqld --skip-grant-tables --console

# In new command window
mysql -u root

# Reset password
ALTER USER 'root'@'localhost' IDENTIFIED BY 'newpassword';
FLUSH PRIVILEGES;
EXIT;

# Restart MySQL normally
```

**Method 3: Using phpMyAdmin** (if you can access it):
1. Open phpMyAdmin
2. Click "User accounts"
3. Find root@localhost
4. Click "Edit privileges"
5. Click "Change password"
6. Enter new password
7. Click "Go"

#### Check User Exists

```sql
SELECT User, Host FROM mysql.user WHERE User = 'root';

-- Create user if missing
CREATE USER 'root'@'localhost' IDENTIFIED BY 'password';
GRANT ALL PRIVILEGES ON *.* TO 'root'@'localhost' WITH GRANT OPTION;
FLUSH PRIVILEGES;
```

#### Update Connection String

```php
// Update password in your code
$conn = new mysqli("localhost", "root", "your_password", "mydb");
```

### 3. Unknown database 'database_name'

**Error Code**: 1049

**Causes**:
- Database doesn't exist
- Typo in database name
- Database not selected
- Wrong MySQL instance

**Solutions**:

#### Create Database

```sql
CREATE DATABASE IF NOT EXISTS database_name;
```

#### List Existing Databases

```sql
SHOW DATABASES;
```

#### Check Database Name

```php
// Database names are case-sensitive on Linux
// Use exact name
$conn = new mysqli("localhost", "root", "", "MyDatabase");  // Wrong
$conn = new mysqli("localhost", "root", "", "mydatabase");  // Correct
```

### 4. Too many connections

**Error Code**: 1040

**Causes**:
- Max connections limit reached
- Connection leaks in application
- Not closing connections properly
- Insufficient max_connections setting

**Solutions**:

#### Increase max_connections

**Edit my.ini/my.cnf**:
```ini
[mysqld]
max_connections = 200
```

#### Check Current Connections

```sql
SHOW STATUS LIKE 'Threads_connected';
SHOW STATUS LIKE 'Max_used_connections';
SHOW PROCESSLIST;
```

#### Kill Idle Connections

```sql
-- Find idle connections
SELECT ID, USER, HOST, DB, COMMAND, TIME
FROM information_schema.PROCESSLIST
WHERE COMMAND = 'Sleep' AND TIME > 300;

-- Kill specific connection
KILL CONNECTION_ID;
```

#### Fix Connection Leaks

```php
// Always close connections
$conn = new mysqli(...);
// ... use connection
$conn->close();

// Use try-finally
try {
    $conn = new mysqli(...);
    // operations
} finally {
    if ($conn) {
        $conn->close();
    }
}
```

### 5. Lost connection to MySQL server during query

**Error Code**: 2013

**Causes**:
- Query timeout
- Large query/result set
- Network issues
- Server crash
- Insufficient resources

**Solutions**:

#### Increase Timeouts

**my.ini/my.cnf**:
```ini
[mysqld]
wait_timeout = 600
interactive_timeout = 600
max_allowed_packet = 64M
```

**PHP**:
```php
ini_set('mysql.connect_timeout', 300);
ini_set('default_socket_timeout', 300);
```

#### Optimize Large Queries

```sql
-- Use LIMIT for large result sets
SELECT * FROM large_table LIMIT 1000;

-- Break into smaller queries
-- Instead of: INSERT INTO ... (1 million rows)
-- Do: INSERT INTO ... (1000 rows) multiple times
```

#### Check Error Logs

**WAMP**:
```
C:\wamp64\logs\mysql.log
C:\wamp64\logs\php_error.log
```

**XAMPP**:
```
C:\xampp\mysql\data\mysql_error.log
C:\xampp\php\logs\php_error_log.txt
```

### 6. MySQL server has gone away

**Error Code**: 2006

**Causes**:
- Connection timeout
- Server restart
- Large packet size
- Network interruption
- Long-running script

**Solutions**:

#### Increase Packet Size

**my.ini/my.cnf**:
```ini
[mysqld]
max_allowed_packet = 64M
```

#### Check Timeout Settings

```sql
SHOW VARIABLES LIKE 'wait_timeout';
SHOW VARIABLES LIKE 'interactive_timeout';

-- Increase if needed
SET GLOBAL wait_timeout = 28800;
SET GLOBAL interactive_timeout = 28800;
```

#### Implement Connection Retry

```php
function getConnection($retries = 3) {
    for ($i = 0; $i < $retries; $i++) {
        try {
            $conn = new mysqli('localhost', 'root', '', 'mydb');
            if (!$conn->connect_error) {
                return $conn;
            }
        } catch (Exception $e) {
            if ($i == $retries - 1) {
                throw $e;
            }
            sleep(1);
        }
    }
}
```

#### Ping Connection

```php
// Check and reconnect if needed
if (!$conn->ping()) {
    $conn = new mysqli('localhost', 'root', '', 'mydb');
}
```

## Connection Testing

### Test from Command Line

```cmd
# Windows WAMP
cd C:\wamp64\bin\mysql\mysql[version]\bin
mysql -u root -p

# Windows XAMPP
cd C:\xampp\mysql\bin
mysql -u root -p

# With specific host/port
mysql -h localhost -P 3306 -u root -p

# With database
mysql -h localhost -u root -p database_name
```

### Test with PHP

Create `test_connection.php`:
```php
<?php
$host = 'localhost';
$user = 'root';
$pass = '';  // your password
$db = 'test';

echo "Testing MySQL Connection...<br>";

// Test with mysqli
$conn = new mysqli($host, $user, $pass, $db);

if ($conn->connect_error) {
    die("Connection failed: " . $conn->connect_error);
}

echo "Connected successfully with mysqli<br>";
echo "MySQL version: " . $conn->server_info . "<br>";

$conn->close();

// Test with PDO
try {
    $pdo = new PDO("mysql:host=$host;dbname=$db", $user, $pass);
    $pdo->setAttribute(PDO::ATTR_ERRMODE, PDO::ERRMODE_EXCEPTION);
    echo "Connected successfully with PDO<br>";
} catch(PDOException $e) {
    echo "PDO Connection failed: " . $e->getMessage();
}
?>
```

### Test phpMyAdmin Access

1. Navigate to `http://localhost/phpmyadmin`
2. Try logging in with root (no password by default)
3. Check for error messages

## Firewall Issues

### Windows Firewall

#### Allow MySQL Through Firewall

1. Open Windows Firewall settings
2. Click "Allow an app through firewall"
3. Click "Change settings"
4. Look for MySQL or add it:
   - Click "Allow another app"
   - Browse to: `C:\wamp64\bin\mysql\mysql[version]\bin\mysqld.exe`
   - Add it
5. Check both Private and Public boxes

#### Command Line

```cmd
# Add firewall rule for MySQL
netsh advfirewall firewall add rule ^
  name="MySQL Server" ^
  dir=in ^
  action=allow ^
  protocol=TCP ^
  localport=3306

# Add rule for Apache
netsh advfirewall firewall add rule ^
  name="Apache HTTP" ^
  dir=in ^
  action=allow ^
  protocol=TCP ^
  localport=80
```

### Third-Party Firewalls

If using Norton, McAfee, etc.:
1. Open firewall settings
2. Add exception for:
   - `mysqld.exe`
   - `httpd.exe` (Apache)
3. Allow port 3306

## Host File Issues

### Check hosts File

**Windows**:
```
C:\Windows\System32\drivers\etc\hosts
```

**Should contain**:
```
127.0.0.1       localhost
::1             localhost
```

### Edit hosts File

1. Open Notepad as Administrator
2. File → Open → Browse to hosts file
3. Check/add localhost entries
4. Save
5. Restart services

## Diagnostic Checklist

When facing connection errors, go through this checklist:

### Service Status
- [ ] MySQL service is running
- [ ] Apache service is running (if using web interface)
- [ ] Check WAMP/XAMPP control panel

### Configuration
- [ ] Verify host (localhost or 127.0.0.1)
- [ ] Verify port (default 3306)
- [ ] Verify username (default root)
- [ ] Verify password (default empty)
- [ ] Check database name

### Network
- [ ] Firewall allows MySQL
- [ ] No port conflicts
- [ ] hosts file correct
- [ ] Can ping localhost

### Files and Permissions
- [ ] MySQL data directory accessible
- [ ] Configuration files correct
- [ ] File permissions OK
- [ ] No disk space issues

### Logs
- [ ] Check MySQL error log
- [ ] Check PHP error log
- [ ] Check Apache error log

## Common Scenarios

### Scenario 1: After Fresh Installation

```php
// Default WAMP/XAMPP connection
$conn = new mysqli("localhost", "root", "", "test");
```

### Scenario 2: After Changing Password

```php
// Update connection string
$conn = new mysqli("localhost", "root", "new_password", "mydb");

// Update phpMyAdmin config
// Edit: C:\wamp64\apps\phpmyadmin\config.inc.php
$cfg['Servers'][$i]['password'] = 'new_password';
```

### Scenario 3: Remote Connection

```php
// Connect from remote machine
$conn = new mysqli("192.168.1.100", "remote_user", "password", "mydb");
```

```sql
-- Grant remote access (on server)
CREATE USER 'remote_user'@'%' IDENTIFIED BY 'password';
GRANT ALL PRIVILEGES ON mydb.* TO 'remote_user'@'%';
FLUSH PRIVILEGES;
```

## Preventive Measures

### 1. Proper Connection Handling

```php
// Use try-catch
try {
    $conn = new mysqli('localhost', 'root', '', 'mydb');
    if ($conn->connect_error) {
        throw new Exception($conn->connect_error);
    }
} catch (Exception $e) {
    error_log("Connection failed: " . $e->getMessage());
    die("Database connection error");
}
```

### 2. Connection Pooling

```php
// Singleton pattern for connections
class Database {
    private static $instance = null;

    public static function getInstance() {
        if (self::$instance == null) {
            self::$instance = new mysqli('localhost', 'root', '', 'mydb');
        }
        return self::$instance;
    }
}
```

### 3. Regular Monitoring

```sql
-- Monitor connections
SHOW STATUS LIKE 'Threads_connected';
SHOW FULL PROCESSLIST;

-- Check for errors
SHOW VARIABLES LIKE 'log_error';
```

## Next Steps

- [Port Conflicts](port-conflicts.md)
- [Migration Between Stacks](migration-between-stacks.md)
- [Troubleshooting Guide](../01-environment-setup/troubleshooting.md)

## Additional Resources

- [MySQL Error Reference](https://dev.mysql.com/doc/mysql-errors/8.0/en/)
- [MySQL Connection Problems](https://dev.mysql.com/doc/refman/8.0/en/problems-connecting.html)
- [PHP MySQLi Documentation](https://www.php.net/manual/en/book.mysqli.php)
