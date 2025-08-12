# XAMPP MySQL Data Recovery

This guide helps you recover your MySQL databases when XAMPP MySQL (MariaDB) fails to start, without deleting the critical `ibdata1` file, which stores your InnoDB data.

---

## Why this is needed

Sometimes MySQL stops working due to corrupted data files or configuration issues. This recovery method uses XAMPP’s built-in backup to restore your data safely.

**Important:** This is an emergency fix, not a permanent solution. Always backup your databases regularly.

---

## Manual Recovery Steps

1. **Stop XAMPP and MySQL service completely**  
   Make sure no MySQL or XAMPP processes are running.

2. **Rename the existing `data` folder**  
   Navigate to your XAMPP installation folder (e.g., `C:\xampp\mysql`) and rename the `data` folder to `data_old`.

3. **Copy the backup folder**  
   Copy the entire `backup` folder inside `mysql` and rename the copy to `data`.

4. **Copy your databases**  
   From the renamed `data_old` folder, copy **all database folders** to the new `data` folder **except** these system folders:  
   - `mysql`  
   - `performance_schema`  
   - `phpmyadmin`  
   - `test`  
   
5. **Copy the InnoDB data file**  
   Copy the file `ibdata1` from the `data_old` folder into the new `data` folder.

6. **Start MySQL from XAMPP Control Panel**  
   Open XAMPP and start MySQL. Your databases should now be accessible.

---

## Using the Automated Recovery Batch Script

To simplify the process above, you can use the included batch script that performs all these steps for you.

### How to use the batch script:

1. Make sure XAMPP and MySQL are stopped.

2. Run the script file `xampp_mysql_recovery.bat` as **Administrator**.

3. When prompted, enter the path to your XAMPP installation folder.  
   - Default is `C:\xampp`.  
   - You can copy-paste the path or just press Enter to accept default.

4. The script will:  
   - Rename your current `data` folder to `data_old` (or `data_old1`, `data_old2`, etc., if previous backups exist).  
   - Copy the `backup` folder to a new `data` folder.  
   - Copy your personal database folders (excluding system ones) to the new `data`.  
   - Copy the `ibdata1` file to the new `data`.

5. After the script finishes, start MySQL from the XAMPP Control Panel.

---

## Important Notes

- **Do NOT delete the `ibdata1` file.** This file contains critical data for InnoDB tables. Deleting it will cause data loss.

- This fix is a temporary emergency recovery. Once your databases are recovered, back them up properly and consider reinstalling XAMPP.

- Always stop MySQL and XAMPP before making changes to the `mysql\data` folder to avoid file locking issues.

---

## Troubleshooting

- If MySQL still does not start, check the MySQL error logs located at:  
  `<xampp_path>\mysql\data\mysql_error.log`

- Verify no other MySQL service is running on the same port (default 3306).

- Make sure you have appropriate permissions to modify XAMPP folders.

---

## License

Feel free to use and modify this script and instructions as needed.

---

*Created to help XAMPP users recover MySQL data safely.*
