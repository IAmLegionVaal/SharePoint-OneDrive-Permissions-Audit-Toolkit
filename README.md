# SharePoint OneDrive Access Review Toolkit

PowerShell tools for SharePoint and OneDrive access review and controlled site administration.

## Audit script

```powershell
powershell.exe -File .\SharePoint_OneDrive_Permissions_Audit_Toolkit.ps1
```

## Repair script

```powershell
powershell.exe -File .\SharePoint_OneDrive_Permissions_Repair_Toolkit.ps1 -InstallModule -DryRun
```

The repair script can install or update PnP.PowerShell, connect interactively to one selected HTTPS site, and correct explicitly selected site-administrator assignments. It records module and site verification information, disconnects after completion, supports dry-run and confirmation, and writes a detailed log.

Example:

```powershell
.\SharePoint_OneDrive_Permissions_Repair_Toolkit.ps1 -SiteUrl https://contoso.sharepoint.com/sites/Support -GrantSiteAdmin admin@contoso.com
```

Review the selected site and account before applying changes. The script does not create or remove sites or content.

## Author

Dewald Pretorius — L2 IT Support Engineer

## Offline evidence analysis (0.1.0-beta.1)

Created by Dewald. See [evidence-analysis](evidence-analysis/README.md) for separately runnable, read-only analysis, synthetic tests and operational runbooks. This addition does not invoke the existing repair scripts. Follow organizational signing policy when running PowerShell.
