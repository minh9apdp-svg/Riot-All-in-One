Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
[System.Windows.Forms.Application]::EnableVisualStyles()
$Store=Join-Path $env:LOCALAPPDATA "RiotAllInOne"; $Db=Join-Path $Store "accounts.json"
New-Item -ItemType Directory -Force -Path $Store | Out-Null
$script:Rows=@()
if(Test-Path $Db){try{$raw=Get-Content -Raw $Db;if($raw.Trim()){$script:Rows=@($raw|ConvertFrom-Json)}}catch{$script:Rows=@()}}
function New-RandomString([int]$Length){
 $alphabet="abcdefghijkmnopqrstuvwxyzABCDEFGHJKLMNPQRSTUVWXYZ23456789";$bytes=New-Object byte[] $Length
 $rng=[Security.Cryptography.RandomNumberGenerator]::Create();$rng.GetBytes($bytes);$sb=New-Object Text.StringBuilder
 for($i=0;$i -lt $Length;$i++){[void]$sb.Append($alphabet[[int]($bytes[$i]%$alphabet.Length)])}
 $rng.Dispose();return $sb.ToString()
}
function New-StrongPassword{
 $sets=@("ABCDEFGHJKLMNPQRSTUVWXYZ","abcdefghijkmnopqrstuvwxyz","23456789","!@#$%*-_");$all=$sets -join "";$chars=New-Object System.Collections.Generic.List[char]
 foreach($set in $sets){$b=New-Object byte[] 1;$r=[Security.Cryptography.RandomNumberGenerator]::Create();$r.GetBytes($b);$chars.Add([char]$set[[int]($b[0]%$set.Length)]);$r.Dispose()}
 $b=New-Object byte[] 12;$r=[Security.Cryptography.RandomNumberGenerator]::Create();$r.GetBytes($b)
 for($i=0;$i -lt 12;$i++){$chars.Add([char]$all[[int]($b[$i]%$all.Length)])};$r.Dispose()
 for($i=$chars.Count-1;$i -gt 0;$i--){$j=Get-Random -Minimum 0 -Maximum ($i+1);$tmp=$chars[$i];$chars[$i]=$chars[$j];$chars[$j]=$tmp}
 return -join $chars.ToArray()
}
function Save-Db{$script:Rows|ConvertTo-Json -Depth 5|Set-Content -Path $Db -Encoding UTF8}
function Refresh-Grid{$grid.Rows.Clear();foreach($item in $script:Rows){[void]$grid.Rows.Add($item.Username,$item.Email,$item.Region,$item.Status,$item.Created)};$count.Text="Saved records: $($script:Rows.Count)"}
$form=New-Object Windows.Forms.Form;$form.Text="Riot All-in-One Creator";$form.Size=New-Object Drawing.Size(970,650);$form.MinimumSize=New-Object Drawing.Size(900,600);$form.StartPosition="CenterScreen";$form.BackColor=[Drawing.Color]::FromArgb(20,22,33);$form.ForeColor=[Drawing.Color]::White;$form.Font=New-Object Drawing.Font("Segoe UI",9)
function LabelAt($text,$x,$y,$w=150){$c=New-Object Windows.Forms.Label;$c.Text=$text;$c.Location=New-Object Drawing.Point($x,$y);$c.Size=New-Object Drawing.Size($w,22);$c.ForeColor=[Drawing.Color]::Gainsboro;$form.Controls.Add($c);return $c}
function TextAt($x,$y,$w){$c=New-Object Windows.Forms.TextBox;$c.Location=New-Object Drawing.Point($x,$y);$c.Size=New-Object Drawing.Size($w,25);$c.BackColor=[Drawing.Color]::FromArgb(39,42,57);$c.ForeColor=[Drawing.Color]::White;$c.BorderStyle="FixedSingle";$form.Controls.Add($c);return $c}
function ButtonAt($text,$x,$y,$w){$c=New-Object Windows.Forms.Button;$c.Text=$text;$c.Location=New-Object Drawing.Point($x,$y);$c.Size=New-Object Drawing.Size($w,32);$c.FlatStyle="Flat";$c.BackColor=[Drawing.Color]::FromArgb(105,75,220);$c.ForeColor=[Drawing.Color]::White;$c.FlatAppearance.BorderSize=0;$form.Controls.Add($c);return $c}
$head=LabelAt "RIOT ALL-IN-ONE" 22 16 400;$head.Font=New-Object Drawing.Font("Segoe UI Semibold",18)
[void](LabelAt "Registration helper | Local account manager | CSV export" 24 49 700)
[void](LabelAt "Username" 24 88 100);$user=TextAt 24 111 205
[void](LabelAt "Email" 250 88 100);$email=TextAt 250 111 220
[void](LabelAt "Password" 490 88 100);$pass=TextAt 490 111 220;$pass.UseSystemPasswordChar=$true
[void](LabelAt "Region" 730 88 100);$region=New-Object Windows.Forms.ComboBox;$region.Location=New-Object Drawing.Point(730,111);$region.Size=New-Object Drawing.Size(200,25);$region.DropDownStyle="DropDownList";[void]$region.Items.AddRange(@("Vietnam","North America","Europe","Asia Pacific","Other"));$region.SelectedIndex=0;$region.BackColor=[Drawing.Color]::FromArgb(39,42,57);$region.ForeColor=[Drawing.Color]::White;$form.Controls.Add($region)
$generate=ButtonAt "Generate details" 24 153 145;$signup=ButtonAt "Open Riot signup" 180 153 145;$save=ButtonAt "Save record" 336 153 125;$reveal=ButtonAt "Show selected password" 472 153 185;$export=ButtonAt "Export CSV" 668 153 120;$remove=ButtonAt "Delete selected" 799 153 131
$grid=New-Object Windows.Forms.DataGridView;$grid.Location=New-Object Drawing.Point(24,205);$grid.Size=New-Object Drawing.Size(906,350);$grid.Anchor="Top,Bottom,Left,Right";$grid.AllowUserToAddRows=$false;$grid.ReadOnly=$true;$grid.MultiSelect=$false;$grid.SelectionMode="FullRowSelect";$grid.AutoSizeColumnsMode="Fill";$grid.RowHeadersVisible=$false;$grid.BackgroundColor=[Drawing.Color]::FromArgb(28,30,43);$grid.ForeColor=[Drawing.Color]::FromArgb(25,25,25)
[void]$grid.Columns.Add("Username","Username");[void]$grid.Columns.Add("Email","Email");[void]$grid.Columns.Add("Region","Region");[void]$grid.Columns.Add("Status","Status");[void]$grid.Columns.Add("Created","Created");$form.Controls.Add($grid)
$count=LabelAt "Saved records: 0" 24 570 200;$count.Anchor="Bottom,Left";$foot=LabelAt "Passwords use Windows DPAPI. CSV export excludes passwords." 24 600 900;$foot.Anchor="Bottom,Left,Right";$foot.ForeColor=[Drawing.Color]::Silver
$generate.Add_Click({$user.Text="Player"+(New-RandomString 8);$pass.Text=New-StrongPassword})
$signup.Add_Click({Start-Process "https://signup.riotgames.com/"})
$save.Add_Click({
 if([string]::IsNullOrWhiteSpace($user.Text)-or[string]::IsNullOrWhiteSpace($email.Text)-or[string]::IsNullOrWhiteSpace($pass.Text)){[Windows.Forms.MessageBox]::Show("Enter username, email and password first.")|Out-Null;return}
 if($script:Rows|Where-Object{$_.Username -eq $user.Text.Trim()}){[Windows.Forms.MessageBox]::Show("This username is already saved locally.")|Out-Null;return}
 $secure=ConvertTo-SecureString $pass.Text -AsPlainText -Force;$cipher=ConvertFrom-SecureString $secure
 $script:Rows+= [pscustomobject]@{Username=$user.Text.Trim();Email=$email.Text.Trim();Region=[string]$region.SelectedItem;Password=$cipher;Status="Pending";Created=(Get-Date).ToString("yyyy-MM-dd HH:mm")}
 Save-Db;Refresh-Grid;$user.Clear();$email.Clear();$pass.Clear()
})
$reveal.Add_Click({
 if($grid.SelectedRows.Count -eq 0){[Windows.Forms.MessageBox]::Show("Select a record first.")|Out-Null;return}
 $name=[string]$grid.SelectedRows[0].Cells[0].Value;$item=$script:Rows|Where-Object{$_.Username -eq $name}|Select-Object -First 1
 try{$sec=ConvertTo-SecureString $item.Password;$ptr=[Runtime.InteropServices.Marshal]::SecureStringToBSTR($sec);try{$plain=[Runtime.InteropServices.Marshal]::PtrToStringBSTR($ptr)}finally{[Runtime.InteropServices.Marshal]::ZeroFreeBSTR($ptr)};[Windows.Forms.MessageBox]::Show(("Username: "+$item.Username+[Environment]::NewLine+"Email: "+$item.Email+[Environment]::NewLine+"Password: "+$plain),"Saved record")|Out-Null}catch{[Windows.Forms.MessageBox]::Show("Unable to decrypt with this Windows user account.")|Out-Null}
})
$remove.Add_Click({if($grid.SelectedRows.Count -eq 0){return};$name=[string]$grid.SelectedRows[0].Cells[0].Value;$answer=[Windows.Forms.MessageBox]::Show("Delete local record for $name?","Confirm","YesNo","Warning");if($answer -eq "Yes"){$script:Rows=@($script:Rows|Where-Object{$_.Username -ne $name});Save-Db;Refresh-Grid}})
$export.Add_Click({$dialog=New-Object Windows.Forms.SaveFileDialog;$dialog.Filter="CSV files (*.csv)|*.csv";$dialog.FileName="riot-accounts.csv";if($dialog.ShowDialog() -eq "OK"){$script:Rows|Select-Object Username,Email,Region,Status,Created|Export-Csv -NoTypeInformation -Encoding UTF8 -Path $dialog.FileName;[Windows.Forms.MessageBox]::Show("CSV exported. Passwords were excluded.")|Out-Null}})
Refresh-Grid
[void]$form.ShowDialog()
