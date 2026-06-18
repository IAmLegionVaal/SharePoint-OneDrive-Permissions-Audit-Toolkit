#requires -Version 5.1
<#
.SYNOPSIS
    SharePoint OneDrive Access Review Toolkit.
.DESCRIPTION
    Readiness and documentation helper for SharePoint and OneDrive access reviews.
#>
[CmdletBinding()]
param([string]$TenantName='contoso',[string]$OutputPath)
$RunStamp=Get-Date -Format 'yyyyMMdd_HHmmss'
if([string]::IsNullOrWhiteSpace($OutputPath)){$OutputPath=Join-Path ([Environment]::GetFolderPath('Desktop')) 'SPO_Access_Review_Reports'}
New-Item -Path $OutputPath -ItemType Directory -Force|Out-Null
function New-Check{param($Area,$Name,$Status,$Value,$Recommendation)[PSCustomObject]@{Area=$Area;Name=$Name;Status=$Status;Value=$Value;Recommendation=$Recommendation}}
$checks=@()
$pnp=Get-Module -ListAvailable PnP.PowerShell|Select-Object -First 1
$checks+=New-Check 'Module' 'PnP.PowerShell' ($(if($pnp){'OK'}else{'Info'})) ($(if($pnp){$pnp.Version}else{'Not installed'})) 'Install when live tenant review is required.'
foreach($hostName in @("$TenantName.sharepoint.com","$TenantName-my.sharepoint.com",'login.microsoftonline.com','graph.microsoft.com')){
try{[void][System.Net.Dns]::GetHostAddresses($hostName);$dns='Resolved'}catch{$dns='DNS failed'}
try{$tcp=Test-NetConnection -ComputerName $hostName -Port 443 -InformationLevel Quiet -WarningAction SilentlyContinue}catch{$tcp=$false}
$checks+=New-Check 'Connectivity' $hostName ($(if($tcp){'OK'}else{'Warning'})) "DNS=$dns; TCP443=$tcp" 'Review DNS, proxy, or internet path.'}
$template='External sharing reviewed','Guest access reviewed','Site owners validated','Sensitivity labels reviewed','Anonymous links reviewed','OneDrive sharing baseline reviewed','Retention requirements checked','Audit logging reviewed'|ForEach-Object{[PSCustomObject]@{ReviewItem=$_;Status='Not assessed';Notes=''}}
$checks|Export-Csv (Join-Path $OutputPath "spo_connectivity_$RunStamp.csv") -NoTypeInformation -Encoding UTF8
$checks|ConvertTo-Json -Depth 5|Set-Content (Join-Path $OutputPath "spo_connectivity_$RunStamp.json") -Encoding UTF8
$template|Export-Csv (Join-Path $OutputPath "access_review_template_$RunStamp.csv") -NoTypeInformation -Encoding UTF8
$md=@('# SharePoint OneDrive Access Review','',"Generated: $(Get-Date)",'')+$template.ForEach({"- [ ] $($_.ReviewItem)"})
$md -join [Environment]::NewLine|Set-Content (Join-Path $OutputPath "access_review_template_$RunStamp.md") -Encoding UTF8
$html="<h1>SharePoint OneDrive Access Review</h1><p>Generated $(Get-Date)</p><h2>Checks</h2>$($checks|ConvertTo-Html -Fragment)<h2>Template</h2>$($template|ConvertTo-Html -Fragment)"
$html|ConvertTo-Html -Title 'SPO Access Review'|Set-Content (Join-Path $OutputPath "spo_access_review_$RunStamp.html") -Encoding UTF8
$checks|Format-Table -AutoSize -Wrap
Write-Host "Reports saved to: $OutputPath" -ForegroundColor Green
Start-Process explorer.exe -ArgumentList "`"$OutputPath`"" -ErrorAction SilentlyContinue
