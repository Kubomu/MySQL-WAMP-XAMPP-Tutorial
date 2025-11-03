# Backup Strategies

## Introduction

Regular backups are essential for protecting your data against loss, corruption, or disasters. This guide covers comprehensive backup strategies for MySQL databases in WAMP/XAMPP environments.

## Types of Backups

### 1. Logical Backups (mysqldump)

**Advantages**:
- Human-readable SQL format
- Platform-independent
- Can backup specific databases/tables
- Easy to edit and review

**Disadvantages**:
- Slower for large databases
- Database must be online
- More storage space required

### 2. Physical Backups

**Advantages**:
- Faster backup and restore
- Include all MySQL files
- Can be done offline

**Disadvantages**:
- Platform-dependent
- Must stop MySQL or use special tools
- Cannot selectively restore tables

### 3. Incremental Backups

**Advantages**:
- Only backup changes since last backup
- Saves storage space
- Faster backup process

**Disadvantages**:
- More complex restore process
- Requires full backup + all incrementals

## Backup Methods

### Method 1: mysqldump (Logical Backup)

#### Basic Database Backup

```bash
# Windows (WAMP)
cd C:\wamp64\bin\mysql\mysql[version]\bin
mysqldump -u root -p database_name > C:\backups\database_name.sql

# Windows (XAMPP)
cd C:\xampp\mysql\bin
mysqldump -u root -p database_name > C:\backups\database_name.sql

# Linux/Mac
mysqldump -u root -p database_name > /backups/database_name.sql
```

#### All Databases

```bash
mysqldump -u root -p --all-databases > all_databases.sql
```

#### Specific Tables

```bash
mysqldump -u root -p database_name table1 table2 > tables.sql
```

#### With Compression

```bash
mysqldump -u root -p database_name | gzip > database_name.sql.gz
```

#### Complete Backup with Options

```bash
mysqldump -u root -p \
  --single-transaction \
  --routines \
  --triggers \
  --events \
  --flush-logs \
  database_name > database_name_$(date +%Y%m%d_%H%M%S).sql
```

**Options Explained**:
- `--single-transaction`: For InnoDB, consistent backup without locking
- `--routines`: Include stored procedures and functions
- `--triggers`: Include triggers
- `--events`: Include scheduled events
- `--flush-logs`: Rotate binary logs

### Method 2: Using phpMyAdmin

#### Export

1. Open phpMyAdmin
2. Select database
3. Click "Export" tab
4. Choose "Custom" method
5. Configure options:
   - Format: SQL
   - Add DROP TABLE
   - Add CREATE TABLE
   - Data: Complete inserts
6. Click "Go"

#### Automated Export

```php
// PHP script for automated phpMyAdmin-style export
<?php
$host = 'localhost';
$user = 'root';
$pass = '';
$db = 'database_name';

$filename = "backup_" . date('Ymd_His') . ".sql";

// Execute mysqldump
exec("mysqldump -u $user -p$pass $db > $filename");

echo "Backup created: $filename";
?>
```

### Method 3: Physical File Backup

**Stop MySQL First**:
```bash
# WAMP: Stop from system tray
# XAMPP: Stop from control panel

# Or via command line
net stop mysql
```

**Copy Data Directory**:
```bash
# WAMP
xcopy C:\wamp64\bin\mysql\mysql[version]\data\database_name C:\backups\database_name /E /I

# XAMPP
xcopy C:\xampp\mysql\data\database_name C:\backups\database_name /E /I
```

**Start MySQL Again**:
```bash
net start mysql
```

### Method 4: Binary Log Backups (Point-in-Time Recovery)

**Enable Binary Logging** in my.ini:
```ini
[mysqld]
log-bin=mysql-bin
binlog-format=ROW
server-id=1
```

**Backup Binary Logs**:
```bash
mysqlbinlog mysql-bin.000001 > binlog_backup.sql
```

## Backup Schedules

### Recommended Schedule

**Small Databases (< 1GB)**:
- Full backup: Daily
- Retention: 7 days
- Storage: Local + Cloud

**Medium Databases (1-10GB)**:
- Full backup: Daily
- Incremental: Hourly (optional)
- Retention: 30 days
- Storage: Multiple locations

**Large Databases (> 10GB)**:
- Full backup: Weekly
- Differential: Daily
- Incremental: Hourly
- Retention: 90 days
- Storage: Distributed

### Example Schedule

| Type | Frequency | Retention | Notes |
|------|-----------|-----------|-------|
| Full | Sunday 2 AM | 4 weeks | Complete database |
| Differential | Daily 2 AM | 1 week | Changes since last full |
| Incremental | Hourly | 24 hours | Changes since last backup |
| Transaction logs | Continuous | 1 week | For point-in-time recovery |

## Automated Backup Scripts

### Windows Batch Script

Create `backup.bat`:
```batch
@echo off
REM MySQL Backup Script

REM Configuration
set MYSQL_BIN=C:\xampp\mysql\bin
set BACKUP_DIR=C:\backups
set DB_NAME=mydatabase
set DB_USER=root
set DB_PASS=yourpassword

REM Create backup directory if not exists
if not exist %BACKUP_DIR% mkdir %BACKUP_DIR%

REM Generate filename with timestamp
set TIMESTAMP=%date:~-4%%date:~3,2%%date:~0,2%_%time:~0,2%%time:~3,2%%time:~6,2%
set TIMESTAMP=%TIMESTAMP: =0%
set FILENAME=%DB_NAME%_%TIMESTAMP%.sql

REM Perform backup
echo Backing up %DB_NAME%...
%MYSQL_BIN%\mysqldump -u %DB_USER% -p%DB_PASS% ^
  --single-transaction ^
  --routines ^
  --triggers ^
  %DB_NAME% > %BACKUP_DIR%\%FILENAME%

REM Compress backup
echo Compressing backup...
powershell Compress-Archive -Path %BACKUP_DIR%\%FILENAME% -DestinationPath %BACKUP_DIR%\%FILENAME%.zip
del %BACKUP_DIR%\%FILENAME%

REM Delete old backups (keep last 7 days)
forfiles /p %BACKUP_DIR% /s /m *.zip /d -7 /c "cmd /c del @path"

echo Backup completed: %FILENAME%.zip
```

**Schedule with Task Scheduler**:
1. Open Task Scheduler
2. Create Basic Task
3. Name: "MySQL Daily Backup"
4. Trigger: Daily at 2:00 AM
5. Action: Start a program
6. Program: C:\path\to\backup.bat
7. Finish

### Linux/Mac Shell Script

Create `backup.sh`:
```bash
#!/bin/bash

# Configuration
MYSQL_USER="root"
MYSQL_PASS="yourpassword"
DB_NAME="mydatabase"
BACKUP_DIR="/backups"
RETENTION_DAYS=7

# Create backup directory
mkdir -p $BACKUP_DIR

# Generate filename
TIMESTAMP=$(date +%Y%m%d_%H%M%S)
FILENAME="${DB_NAME}_${TIMESTAMP}.sql"

# Perform backup
echo "Backing up $DB_NAME..."
mysqldump -u $MYSQL_USER -p$MYSQL_PASS \
  --single-transaction \
  --routines \
  --triggers \
  $DB_NAME > $BACKUP_DIR/$FILENAME

# Compress
echo "Compressing..."
gzip $BACKUP_DIR/$FILENAME

# Delete old backups
echo "Cleaning old backups..."
find $BACKUP_DIR -name "${DB_NAME}_*.sql.gz" -mtime +$RETENTION_DAYS -delete

echo "Backup completed: ${FILENAME}.gz"

# Optional: Upload to cloud storage
# aws s3 cp $BACKUP_DIR/${FILENAME}.gz s3://your-bucket/backups/
```

**Make executable and schedule**:
```bash
chmod +x backup.sh

# Add to crontab (daily at 2 AM)
crontab -e
# Add line:
0 2 * * * /path/to/backup.sh >> /var/log/mysql_backup.log 2>&1
```

## Restore Procedures

### Restore from mysqldump

#### Basic Restore

```bash
mysql -u root -p database_name < backup.sql
```

#### Create Database First

```bash
mysql -u root -p -e "CREATE DATABASE IF NOT EXISTS database_name;"
mysql -u root -p database_name < backup.sql
```

#### Restore All Databases

```bash
mysql -u root -p < all_databases.sql
```

#### Restore from Compressed Backup

```bash
gunzip < backup.sql.gz | mysql -u root -p database_name
# or
zcat backup.sql.gz | mysql -u root -p database_name
```

### Restore Using phpMyAdmin

1. Open phpMyAdmin
2. Select database (or create new one)
3. Click "Import" tab
4. Choose file
5. Click "Go"

**For large files**: Increase PHP limits or use command line.

### Point-in-Time Recovery

```bash
# 1. Restore full backup
mysql -u root -p database_name < full_backup.sql

# 2. Apply binary logs up to specific time
mysqlbinlog --stop-datetime="2024-11-15 14:30:00" \
  mysql-bin.000001 mysql-bin.000002 | \
  mysql -u root -p database_name
```

## Backup Verification

### Test Restore Regularly

```bash
# Restore to test database
mysql -u root -p -e "CREATE DATABASE test_restore;"
mysql -u root -p test_restore < backup.sql

# Verify tables
mysql -u root -p test_restore -e "SHOW TABLES;"

# Check record counts
mysql -u root -p test_restore -e "SELECT COUNT(*) FROM users;"

# Drop test database
mysql -u root -p -e "DROP DATABASE test_restore;"
```

### Checksum Verification

```bash
# Create checksum of backup
md5sum backup.sql > backup.sql.md5

# Verify checksum
md5sum -c backup.sql.md5
```

### Automated Testing

```bash
#!/bin/bash
# Test restore script

TEST_DB="test_restore_$(date +%Y%m%d)"
BACKUP_FILE=$1

# Create test database
mysql -u root -p -e "CREATE DATABASE $TEST_DB;"

# Restore
mysql -u root -p $TEST_DB < $BACKUP_FILE

# Verify
TABLE_COUNT=$(mysql -u root -p -N -e "SELECT COUNT(*) FROM information_schema.tables WHERE table_schema='$TEST_DB';")

if [ $TABLE_COUNT -gt 0 ]; then
    echo "✓ Backup verified successfully ($TABLE_COUNT tables restored)"
    mysql -u root -p -e "DROP DATABASE $TEST_DB;"
    exit 0
else
    echo "✗ Backup verification failed"
    exit 1
fi
```

## Backup Storage

### Local Storage

**Pros**:
- Fast backup/restore
- No internet required
- Full control

**Cons**:
- Vulnerable to local disasters
- Limited by disk space

**Best practices**:
- Use external drives
- Separate physical location
- Regular rotation

### Cloud Storage

**Options**:
- Amazon S3
- Google Cloud Storage
- Microsoft Azure
- Dropbox
- Backblaze

**Example: Upload to S3**:
```bash
# Using AWS CLI
aws s3 cp backup.sql.gz s3://your-bucket/backups/

# Sync directory
aws s3 sync /backups s3://your-bucket/backups/
```

**Example: Upload to Google Drive**:
```bash
# Using rclone
rclone copy /backups remote:mysql-backups
```

### Network Storage

```bash
# Copy to network share
# Windows
xcopy C:\backups\*.sql \\server\backups\ /D

# Linux
rsync -avz /backups/ user@server:/remote/backups/
```

## 3-2-1 Backup Rule

**3** copies of data:
- Original
- Local backup
- Offsite backup

**2** different media types:
- Hard drive
- Cloud storage

**1** copy offsite:
- Cloud
- Remote location

## Backup Security

### Encrypt Backups

```bash
# Encrypt with GPG
mysqldump -u root -p database_name | \
  gzip | \
  gpg --encrypt --recipient your@email.com \
  > backup.sql.gz.gpg

# Decrypt and restore
gpg --decrypt backup.sql.gz.gpg | \
  gunzip | \
  mysql -u root -p database_name
```

### Secure Storage

- Encrypt storage medium
- Restrict access permissions
- Use secure transfer (SFTP, HTTPS)
- Regular security audits

## Monitoring and Alerts

### Log Backups

```bash
# Add logging to backup script
LOG_FILE="/var/log/mysql_backup.log"

echo "$(date): Starting backup" >> $LOG_FILE
# backup commands
if [ $? -eq 0 ]; then
    echo "$(date): Backup successful" >> $LOG_FILE
else
    echo "$(date): Backup failed" >> $LOG_FILE
    # Send alert
fi
```

### Email Notifications

```bash
# Send email on completion
echo "Backup completed successfully" | \
  mail -s "MySQL Backup Status" admin@example.com

# Send on failure
if [ $? -ne 0 ]; then
    echo "Backup failed! Check logs." | \
      mail -s "ALERT: MySQL Backup Failed" admin@example.com
fi
```

## Disaster Recovery Plan

### 1. Documentation

- Backup procedures
- Restore procedures
- Contact information
- System configurations

### 2. Recovery Time Objective (RTO)

- How quickly must database be restored?
- Minutes, hours, days?

### 3. Recovery Point Objective (RPO)

- How much data loss is acceptable?
- Determines backup frequency

### 4. Testing

- Regular restore tests
- Disaster recovery drills
- Document test results

## Checklist

### Setup
- [ ] Choose backup method
- [ ] Configure backup schedule
- [ ] Set up automation
- [ ] Test backup process
- [ ] Configure storage

### Regular Tasks
- [ ] Verify backups complete
- [ ] Test restore monthly
- [ ] Monitor disk space
- [ ] Review logs
- [ ] Update procedures

### Security
- [ ] Encrypt backups
- [ ] Secure storage
- [ ] Restrict access
- [ ] Audit regularly

### Disaster Recovery
- [ ] Document procedures
- [ ] Define RTO/RPO
- [ ] Test recovery plan
- [ ] Train team
- [ ] Review annually

## Next Steps

- [Security Practices](security-practices.md)
- [Performance Optimization](performance-optimization.md)
- [Database Design](database-design.md)

## Additional Resources

- [MySQL Backup and Recovery](https://dev.mysql.com/doc/refman/8.0/en/backup-and-recovery.html)
- [mysqldump Documentation](https://dev.mysql.com/doc/refman/8.0/en/mysqldump.html)
- [Point-in-Time Recovery](https://dev.mysql.com/doc/refman/8.0/en/point-in-time-recovery.html)
