# Migration Between WAMP and XAMPP

## Introduction

Sometimes you need to migrate from WAMP to XAMPP or vice versa. This guide covers the complete migration process, including databases, configurations, and websites.

## Pre-Migration Checklist

### Document Current Setup
- [ ] List all databases
- [ ] List all websites/projects
- [ ] Note custom configurations
- [ ] Document installed PHP extensions
- [ ] Record MySQL users and permissions
- [ ] Note virtual hosts
- [ ] Backup everything!

### Verify Versions
- [ ] Check current PHP version
- [ ] Check current MySQL version
- [ ] Check current Apache version
- [ ] Ensure compatibility with target stack

## Migration Process

### Phase 1: Backup Everything

#### Backup Databases

**Using mysqldump**:
```cmd
# WAMP
cd C:\wamp64\bin\mysql\mysql[version]\bin
mysqldump -u root -p --all-databases > C:\backup\all_databases.sql

# XAMPP
cd C:\xampp\mysql\bin
mysqldump -u root -p --all-databases > C:\backup\all_databases.sql
```

**Or backup specific databases**:
```cmd
mysqldump -u root -p database1 > C:\backup\database1.sql
mysqldump -u root -p database2 > C:\backup\database2.sql
```

#### Backup Website Files

**WAMP**:
```cmd
# Copy entire www directory
xcopy C:\wamp64\www C:\backup\www /E /I /H
```

**XAMPP**:
```cmd
# Copy entire htdocs directory
xcopy C:\xampp\htdocs C:\backup\htdocs /E /I /H
```

#### Backup Configuration Files

**WAMP**:
```cmd
# Apache config
copy C:\wamp64\bin\apache\apache[version]\conf\httpd.conf C:\backup\

# MySQL config
copy C:\wamp64\bin\mysql\mysql[version]\my.ini C:\backup\

# PHP config
copy C:\wamp64\bin\php\php[version]\php.ini C:\backup\

# Virtual hosts
copy C:\wamp64\bin\apache\apache[version]\conf\extra\httpd-vhosts.conf C:\backup\
```

**XAMPP**:
```cmd
# Apache config
copy C:\xampp\apache\conf\httpd.conf C:\backup\

# MySQL config
copy C:\xampp\mysql\bin\my.ini C:\backup\

# PHP config
copy C:\xampp\php\php.ini C:\backup\

# Virtual hosts
copy C:\xampp\apache\conf\extra\httpd-vhosts.conf C:\backup\
```

### Phase 2: Install Target Stack

#### Stop Source Stack

**WAMP**:
- Left-click WAMP icon
- Select "Stop All Services"

**XAMPP**:
- Open XAMPP Control Panel
- Stop all services

#### Install New Stack

1. Download WAMP or XAMPP from official website
2. Run installer
3. Choose different installation directory if keeping both
4. Complete installation
5. Don't start services yet

### Phase 3: Restore Databases

#### Start MySQL on New Stack

**WAMP**:
- Start WAMP
- Wait for green icon

**XAMPP**:
- Open XAMPP Control Panel
- Start MySQL

#### Import Databases

**Method 1: Command Line**:
```cmd
# WAMP
cd C:\wamp64\bin\mysql\mysql[version]\bin
mysql -u root -p < C:\backup\all_databases.sql

# XAMPP
cd C:\xampp\mysql\bin
mysql -u root -p < C:\backup\all_databases.sql
```

**Method 2: phpMyAdmin**:
1. Open phpMyAdmin
2. Create databases if needed
3. Click "Import"
4. Choose backup file
5. Click "Go"

**For large files**, you may need to:
- Split file into smaller parts
- Increase PHP upload limits
- Use command line method

#### Verify Database Import

```sql
SHOW DATABASES;
USE database_name;
SHOW TABLES;
SELECT COUNT(*) FROM table_name;
```

### Phase 4: Restore Website Files

#### Copy Project Files

**WAMP → XAMPP**:
```cmd
xcopy C:\backup\www\* C:\xampp\htdocs\ /E /I /H
```

**XAMPP → WAMP**:
```cmd
xcopy C:\backup\htdocs\* C:\wamp64\www\ /E /I /H
```

#### Update File Paths in Code

```php
// Old WAMP path
// define('ROOT', 'C:/wamp64/www/myproject/');

// New XAMPP path
define('ROOT', 'C:/xampp/htdocs/myproject/');
```

### Phase 5: Update Configuration

#### PHP Configuration

**Compare php.ini files**:
```cmd
# Check important settings:
- upload_max_filesize
- post_max_size
- max_execution_time
- memory_limit
- error_reporting
- display_errors
```

**Copy custom settings** to new php.ini

#### MySQL Configuration

**Compare my.ini files**:
```ini
# Check important settings:
- port
- max_connections
- innodb_buffer_pool_size
- character-set-server
```

**Update my.ini** in new stack if needed

#### Apache Configuration

**Virtual Hosts**:

Copy virtual host configurations from old httpd-vhosts.conf:

```apache
<VirtualHost *:80>
    ServerName myproject.local
    # WAMP
    # DocumentRoot "C:/wamp64/www/myproject"
    # <Directory "C:/wamp64/www/myproject">

    # XAMPP
    DocumentRoot "C:/xampp/htdocs/myproject"
    <Directory "C:/xampp/htdocs/myproject">
        AllowOverride All
        Require all granted
    </Directory>
</VirtualHost>
```

**Update hosts file**:
```
C:\Windows\System32\drivers\etc\hosts
```

Add:
```
127.0.0.1  myproject.local
```

### Phase 6: Update Database Connections

#### Update Connection Strings

```php
// Check and update:
// - Host (usually stays localhost)
// - Port (usually stays 3306)
// - Username (usually stays root)
// - Password (might be different)

// Old connection
$conn = new mysqli('localhost', 'root', '', 'mydb');

// Verify and update if needed
$conn = new mysqli('localhost', 'root', 'newpassword', 'mydb');
```

#### Update Configuration Files

**WordPress** (wp-config.php):
```php
define('DB_NAME', 'database_name');
define('DB_USER', 'root');
define('DB_PASSWORD', '');  // Update if changed
define('DB_HOST', 'localhost');
```

**Laravel** (.env):
```
DB_CONNECTION=mysql
DB_HOST=127.0.0.1
DB_PORT=3306
DB_DATABASE=database_name
DB_USERNAME=root
DB_PASSWORD=  # Update if changed
```

### Phase 7: Test Everything

#### Test Checklist

- [ ] All services start properly
- [ ] Can access localhost
- [ ] Can access phpMyAdmin
- [ ] All databases present
- [ ] All tables have data
- [ ] Can connect to database from code
- [ ] All websites/projects work
- [ ] File uploads work
- [ ] Sessions work
- [ ] Email sending works (if configured)
- [ ] Cron jobs/scheduled tasks work

#### Test Database Connections

```php
// Create test.php in htdocs/www
<?php
$conn = new mysqli('localhost', 'root', '', 'test');

if ($conn->connect_error) {
    die("Connection failed: " . $conn->connect_error);
}

echo "Connected successfully<br>";
echo "MySQL version: " . $conn->server_info . "<br>";

// Test query
$result = $conn->query("SHOW DATABASES");
echo "Databases:<br>";
while ($row = $result->fetch_array()) {
    echo "- " . $row[0] . "<br>";
}

$conn->close();
?>
```

#### Test Website Functionality

- Browse all pages
- Test forms
- Test file uploads
- Test user authentication
- Test database operations
- Check error logs

## Common Issues and Solutions

### Issue 1: Database Connection Errors

**Problem**: Can't connect to database after migration

**Solution**:
```php
// Verify connection parameters
// Check MySQL is running
// Test connection with command line:
mysql -u root -p
```

### Issue 2: Permission Errors

**Problem**: Can't access files or write to directories

**Solution**:
```cmd
# Windows: Set folder permissions
# Right-click folder → Properties → Security
# Give Full Control to Users

# Or from command line:
icacls "C:\xampp\htdocs\myproject" /grant Users:F /T
```

### Issue 3: Missing PHP Extensions

**Problem**: Site shows errors about missing PHP extensions

**Solution**:

Edit php.ini and enable extensions:
```ini
; Find and uncomment needed extensions
extension=mysqli
extension=pdo_mysql
extension=mbstring
extension=curl
extension=gd
```

Restart Apache after changes.

### Issue 4: Different PHP Versions

**Problem**: Code works on old stack but not new one

**Solutions**:
- Check PHP version compatibility
- Update deprecated code
- Or install same PHP version in new stack

### Issue 5: URL Rewriting Issues

**Problem**: Clean URLs don't work

**Solution**:

Enable mod_rewrite in httpd.conf:
```apache
# Find and uncomment:
LoadModule rewrite_module modules/mod_rewrite.so
```

Verify .htaccess is present and correct:
```apache
RewriteEngine On
RewriteBase /

RewriteCond %{REQUEST_FILENAME} !-f
RewriteCond %{REQUEST_FILENAME} !-d
RewriteRule ^(.*)$ index.php/$1 [L]
```

## Running Both Stacks Simultaneously

### Use Different Ports

If you want to run both WAMP and XAMPP:

**WAMP** (keep on default ports):
- Apache: 80, 443
- MySQL: 3306

**XAMPP** (change to alternate ports):
- Apache: 8080, 4443
- MySQL: 3307

### Configure Second Stack

**XAMPP with alternate ports**:

**Apache** (httpd.conf):
```apache
Listen 8080
ServerName localhost:8080
```

**Apache SSL** (httpd-ssl.conf):
```apache
Listen 4443
<VirtualHost _default_:4443>
```

**MySQL** (my.ini):
```ini
[mysqld]
port = 3307

[client]
port = 3307
```

**phpMyAdmin** (config.inc.php):
```php
$cfg['Servers'][$i]['host'] = 'localhost:3307';
```

### Access Different Stacks

- **WAMP**: `http://localhost`
- **XAMPP**: `http://localhost:8080`
- **WAMP phpMyAdmin**: `http://localhost/phpmyadmin`
- **XAMPP phpMyAdmin**: `http://localhost:8080/phpmyadmin`

## Migration Strategies

### Strategy 1: Clean Migration

1. Backup source stack
2. Uninstall source stack
3. Install target stack
4. Restore backups
5. Test everything

**Pros**: Clean setup, no conflicts
**Cons**: No rollback if issues

### Strategy 2: Parallel Installation

1. Install target stack on different ports
2. Test everything on target stack
3. Once confirmed working, switch ports
4. Uninstall old stack

**Pros**: Can test before switching
**Cons**: Uses more resources

### Strategy 3: Gradual Migration

1. Install target stack
2. Migrate databases first
3. Test database access
4. Migrate files
5. Migrate configurations
6. Switch when ready

**Pros**: Step-by-step validation
**Cons**: Takes longer

## Rollback Plan

If migration fails:

### Option 1: Restore from Backup

1. Stop new stack
2. Reinstall old stack (if removed)
3. Restore databases from backup
4. Restore files from backup
5. Restore configurations

### Option 2: Use Parallel Installation

If you kept both stacks:
1. Switch back to old ports
2. Update DNS/hosts
3. Continue using old stack

## Post-Migration

### Cleanup

- [ ] Remove old stack (after confirming new one works)
- [ ] Update documentation
- [ ] Update team/colleagues
- [ ] Clean up backup files (keep recent ones)
- [ ] Update bookmarks

### Optimization

- [ ] Review and optimize new configuration
- [ ] Test performance
- [ ] Update monitoring/logging
- [ ] Document new setup

## Tools and Scripts

### Automated Migration Script

```batch
@echo off
REM Automated Migration Script

echo === MySQL WAMP/XAMPP Migration Tool ===
echo.

echo Step 1: Backup Databases
C:\wamp64\bin\mysql\mysql[version]\bin\mysqldump -u root -p --all-databases > C:\migration\databases_backup.sql

echo Step 2: Backup Files
xcopy C:\wamp64\www C:\migration\www /E /I /H

echo Step 3: Backup Configs
copy C:\wamp64\bin\apache\apache[version]\conf\httpd.conf C:\migration\
copy C:\wamp64\bin\mysql\mysql[version]\my.ini C:\migration\

echo.
echo Migration backup completed!
echo Files saved to C:\migration\
echo.
echo Next steps:
echo 1. Install XAMPP
echo 2. Run restore script
pause
```

## Checklist Summary

### Before Migration
- [ ] Backup all databases
- [ ] Backup all files
- [ ] Backup configurations
- [ ] Document current setup
- [ ] Test backups

### During Migration
- [ ] Install new stack
- [ ] Restore databases
- [ ] Restore files
- [ ] Update configurations
- [ ] Update connection strings

### After Migration
- [ ] Test all functionality
- [ ] Verify data integrity
- [ ] Check error logs
- [ ] Update documentation
- [ ] Monitor for issues

## Next Steps

- [Port Conflicts](port-conflicts.md)
- [Connection Errors](connection-errors.md)
- [Troubleshooting Guide](../01-environment-setup/troubleshooting.md)

## Additional Resources

- [WAMP Documentation](https://www.wampserver.com/)
- [XAMPP Documentation](https://www.apachefriends.org/documentation.html)
- [MySQL Data Migration](https://dev.mysql.com/doc/refman/8.0/en/data-migration.html)
