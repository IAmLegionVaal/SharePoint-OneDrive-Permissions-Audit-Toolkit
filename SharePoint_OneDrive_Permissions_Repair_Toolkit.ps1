[CmdletBinding(SupportsShouldProcess=$true,ConfirmImpact='High')]
param(
 [switch]$InstallModule,
 [switch]$UpdateModule,
 [string]$SiteUrl,
 [string[]]$GrantSiteAdmin,
 [string[]]$RemoveSiteAdmin,
 [switch]$DryRun,[switch]$Yes,
 [string]$OutputPath=(Join-Path $env:LOCALAPPDATA 'SharePointPermissionsRepair')
)
$ErrorActionPreference='Stop';$script:Failures=0;$script:Actions=0
$run=Join-Path $OutputPath (Get-Date -Format yyyyMMdd_HHmmss);New-Item -ItemType Directory $run -Force|Out-Null
$log=Join-Path $run 'repair.log';$before=Join-Path $run 'before.json';$after=Join-Path $run 'after.json'
function Log($m){"$(Get-Date -Format 'yyyy-MM-dd HH:mm:ss') $m"|Tee-Object -FilePath $log -Append}
function State{[pscustomobject]@{Collected=Get-Date;Module=Get-Module PnP.PowerShell -ListAvailable|Select-Object Name,Version,Path;Connectivity=if($SiteUrl){Test-NetConnection ([uri]$SiteUrl).Host -Port 443 -InformationLevel Quiet -WarningAction SilentlyContinue}else{$null}}}
function Act($d,[scriptblock]$a){$script:Actions++;Log $d;if($DryRun){Log "DRY-RUN: $d";return};try{&$a;Log "SUCCESS: $d"}catch{$script:Failures++;Log "FAILED: $d - $($_.Exception.Message)"}}
State|ConvertTo-Json -Depth 5|Set-Content $before -Encoding UTF8
if(-not($InstallModule -or $UpdateModule -or $GrantSiteAdmin -or $RemoveSiteAdmin)){Write-Error 'Choose at least one repair action.';exit 2}
if(($GrantSiteAdmin -or $RemoveSiteAdmin) -and -not $SiteUrl){Write-Error '-SiteUrl is required for permission changes.';exit 2}
if($SiteUrl -and $SiteUrl -notmatch '^https://'){Write-Error 'SiteUrl must use HTTPS.';exit 2}
if(-not $Yes -and -not $DryRun){if((Read-Host 'Apply selected SharePoint permission repairs? Type YES') -ne 'YES'){Log 'Cancelled.';exit 10}}
if($InstallModule){Act 'Installing PnP.PowerShell for the current user' {Install-Module PnP.PowerShell -Scope CurrentUser -Force -AllowClobber}}
if($UpdateModule){Act 'Updating PnP.PowerShell' {Update-Module PnP.PowerShell -Force}}
$needsConnection=[bool]($GrantSiteAdmin -or $RemoveSiteAdmin)
if($needsConnection){Act "Connecting to $SiteUrl" {Import-Module PnP.PowerShell -ErrorAction Stop;Connect-PnPOnline -Url $SiteUrl -Interactive}}
foreach($owner in @($GrantSiteAdmin)){Act "Granting site collection administrator to $owner" {Set-PnPSiteCollectionAdmin -Owners $owner}}
foreach($owner in @($RemoveSiteAdmin)){Act "Removing site collection administrator from $owner" {Remove-PnPSiteCollectionAdmin -Owners $owner -Confirm:$false}}
$verification=[ordered]@{Collected=Get-Date;Module=Get-Module PnP.PowerShell -ListAvailable|Select-Object Name,Version,Path}
if($needsConnection -and -not $DryRun){$verification.Site=$SiteUrl;$verification.Administrators=Get-PnPSiteCollectionAdmin|Select-Object Title,Email,LoginName}
[pscustomobject]$verification|ConvertTo-Json -Depth 6|Set-Content $after -Encoding UTF8
if($needsConnection -and -not $DryRun){Disconnect-PnPOnline -ErrorAction SilentlyContinue}
if($script:Failures){Log "Completed with $script:Failures failure(s).";exit 20};Log "Repair completed. Actions: $script:Actions";exit 0
