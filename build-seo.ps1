param(
  [switch]$Quiet
)

$ErrorActionPreference = "Stop"
$utf8NoBom = New-Object System.Text.UTF8Encoding($false)
$rootDir = (Get-Location).Path
$dataPath = Join-Path $rootDir "india-locations.json"
$data = Get-Content $dataPath -Raw -Encoding UTF8 | ConvertFrom-Json

$brand = $data.brand
$services = $data.services
$states = $data.states
$today = "2026-12-02"

$locRoot = Join-Path $rootDir "locations"
if (Test-Path $locRoot) {
  Remove-Item $locRoot -Recurse -Force
}
New-Item -ItemType Directory -Path $locRoot -Force | Out-Null

function Escape-Html([string]$s) {
  if (-not $s) { return "" }
  return [System.Net.WebUtility]::HtmlEncode($s)
}

function Escape-Xml([string]$s) {
  if (-not $s) { return "" }
  return $s.Replace("&", "&amp;").Replace("<", "&lt;").Replace(">", "&gt;").Replace('"', "&quot;").Replace("'", "&apos;")
}

function Get-AvailableServices([object]$cityObj) {
  if (-not $cityObj -or $cityObj.tier -eq "full") {
    return $services
  }
  return @($services | Where-Object { -not $_.requiresMajorCenter })
}

function Build-Keywords([string]$locName, [string]$stateName, [object]$svc) {
  if ($svc) {
    return @(
      "$($svc.name) in $locName",
      "Best $($svc.name) Centre in $locName",
      "$($svc.name) Cost in $locName",
      "$($svc.name) Near Me in $locName",
      "Diagnostic Centre in $locName",
      "Pathology Lab in $locName",
      "Blood Test in $locName",
      "Home Sample Collection in $locName",
      "$($svc.name) in $stateName",
      "Online $($svc.name) Booking $locName"
    )
  }
  return @(
    "Best Diagnostic Centre in $locName",
    "MRI Scan Centre in $locName",
    "Blood Test in $locName",
    "Pathology Lab in $locName",
    "CT Scan in $locName",
    "X-Ray Centre in $locName",
    "Ultrasound Centre in $locName",
    "Full Body Checkup in $locName",
    "Diagnostic Services in $stateName",
    "Home Blood Collection in $locName"
  )
}

function Render-PageHtml {
  param(
    [string]$Title,
    [string]$Description,
    [string]$KeywordsCsv,
    [string]$CanonicalUrl,
    [string]$OgImage,
    [string]$H1,
    [string]$HeroTag,
    [string]$HeroSub,
    [string]$BreadcrumbHtml,
    [string]$BreadcrumbSchemaJson,
    [string]$EntitySchemaJson,
    [string]$FaqSchemaJson,
    [string]$MainBodyHtml
  )

  $tEsc = Escape-Html $Title
  $dEsc = Escape-Html $Description
  $kEsc = Escape-Html $KeywordsCsv
  $cEsc = Escape-Html $CanonicalUrl
  $iEsc = Escape-Html $OgImage

  return @"
<!DOCTYPE html>
<html lang="en-IN" class="scroll-smooth">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>$tEsc</title>
  <meta name="description" content="$dEsc">
  <meta name="keywords" content="$kEsc">
  <meta name="robots" content="index, follow, max-image-preview:large, max-snippet:-1">
  <meta name="author" content="$($brand.name)">
  <meta name="theme-color" content="#0284c7">
  <meta name="geo.region" content="IN">
  <link rel="canonical" href="$cEsc">
  <link rel="icon" href="/favicon.ico" sizes="any">
  <link rel="icon" type="image/svg+xml" href="/favicon.svg">
  <link rel="icon" type="image/png" sizes="48x48" href="/favicon-48x48.png">
  <link rel="apple-touch-icon" sizes="180x180" href="/apple-touch-icon.png">
  <meta property="og:type" content="website">
  <meta property="og:site_name" content="$($brand.name)">
  <meta property="og:locale" content="en_IN">
  <meta property="og:url" content="$cEsc">
  <meta property="og:title" content="$tEsc">
  <meta property="og:description" content="$dEsc">
  <meta property="og:image" content="$iEsc">
  <meta name="twitter:card" content="summary_large_image">
  <meta name="twitter:title" content="$tEsc">
  <meta name="twitter:description" content="$dEsc">
  <meta name="twitter:image" content="$iEsc">
  <link rel="preconnect" href="https://fonts.googleapis.com">
  <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
  <link href="https://fonts.googleapis.com/css2?family=Outfit:wght@500;600;700;800&family=Plus+Jakarta+Sans:wght@400;500;600;700&display=swap" rel="stylesheet">
  <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
  <link rel="stylesheet" href="/styles.min.css?v=16.0">
  <script type="application/ld+json">
  {
    "@context": "https://schema.org",
    "@graph": [
      $BreadcrumbSchemaJson,
      $EntitySchemaJson,
      $FaqSchemaJson
    ]
  }
  </script>
</head>
<body>
  <div class="top-bar">
    <div class="container top-bar-content">
      <div class="top-bar-left">
        <span class="badge-live"><i class="fa-solid fa-circle-dot"></i> 24x7 Open Diagnostic Coordination</span>
        <span class="top-info-item"><i class="fa-solid fa-house-medical"></i> Home Sample, X-Ray &amp; ECG</span>
        <span class="top-info-item"><i class="fa-solid fa-clock"></i> Reports in 2–4 Hours</span>
      </div>
      <div class="top-bar-right">
        <a href="tel:$($brand.phone)" class="top-phone"><i class="fa-solid fa-phone-volume"></i> <span>Helpdesk: <strong>$($brand.phoneDisplay)</strong></span></a>
        <a href="https://wa.me/$($brand.whatsapp)" target="_blank" rel="noopener noreferrer" class="top-wa"><i class="fa-brands fa-whatsapp"></i> WhatsApp</a>
      </div>
    </div>
  </div>

  <header class="navbar" id="navbar">
    <div class="container nav-container">
      <a href="/" class="brand-logo" aria-label="$($brand.name) Home">
        <div class="logo-icon"><i class="fa-solid fa-heart-pulse"></i></div>
        <div class="logo-text">
          <span class="logo-title">HOME <span class="highlight">DIAGNOSTICS</span></span>
          <span class="logo-subtitle">Advanced Medical Imaging &amp; Doorstep Healthcare</span>
        </div>
      </a>
      <div class="nav-actions">
        <a href="tel:$($brand.phone)" class="btn btn-outline nav-call-btn"><i class="fa-solid fa-phone"></i> <span class="nav-phone-text">$($brand.phoneDisplay)</span></a>
        <a href="/#booking" class="btn btn-primary nav-book-btn"><i class="fa-regular fa-calendar-check"></i> Book Now</a>
      </div>
    </div>
  </header>

  <main>
    <section class="page-hero">
      <div class="page-hero-container">
        <nav class="breadcrumb-trail" aria-label="Breadcrumb">$BreadcrumbHtml</nav>
        <div class="page-hero-tag"><i class="fa-solid fa-location-dot"></i> $HeroTag</div>
        <h1 class="page-hero-title">$H1</h1>
        <p class="page-hero-lead">$HeroSub</p>
        <div class="page-hero-actions">
          <a href="/#booking" class="btn btn-primary btn-lg"><i class="fa-regular fa-calendar-check"></i> Book Online Appointment</a>
          <a href="tel:$($brand.phone)" class="btn btn-emergency btn-lg"><i class="fa-solid fa-phone"></i> Call $($brand.phoneDisplay)</a>
          <a href="https://wa.me/$($brand.whatsapp)?text=Hello%2C%20I%20want%20to%20book%20a%20diagnostic%20test" target="_blank" rel="noopener noreferrer" class="btn btn-chat-wa btn-lg"><i class="fa-brands fa-whatsapp"></i> WhatsApp Booking</a>
        </div>
      </div>
    </section>

    $MainBodyHtml
  </main>

  <footer class="footer">
    <div class="container footer-content">
      <div class="footer-brand">
        <div class="logo-title white-text">HOME <span class="highlight">DIAGNOSTICS</span></div>
        <p>Connecting patients across Bihar, Jharkhand, Uttar Pradesh (Noida), Delhi NCR, Mumbai, Gujarat &amp; Madhya Pradesh with NABL &amp; AERB accredited partner diagnostic centers and sterile doorstep home testing.</p>
        <div class="footer-contact-highlight"><i class="fa-solid fa-phone"></i> Helpline: <a href="tel:$($brand.phone)">$($brand.phoneDisplay)</a></div>
      </div>
      <div class="footer-col">
        <h3>Quick Links</h3>
        <ul>
          <li><a href="/">Main Diagnostic Portal</a></li>
          <li><a href="/#services">All Diagnostic Services</a></li>
          <li><a href="/#india-locations">Target Service Locations</a></li>
          <li><a href="/#booking">Book Appointment Online</a></li>
        </ul>
      </div>
      <div class="footer-col">
        <h3>Target Hubs</h3>
        <ul>
          <li><a href="/bihar">Bihar Diagnostics</a></li>
          <li><a href="/jharkhand">Jharkhand Diagnostics</a></li>
          <li><a href="/uttar-pradesh">Uttar Pradesh Diagnostics</a></li>
          <li><a href="/uttar-pradesh/noida">Noida Diagnostics</a></li>
          <li><a href="/delhi">Delhi NCR Diagnostics</a></li>
          <li><a href="/maharashtra/mumbai">Mumbai Diagnostics</a></li>
          <li><a href="/gujarat">Gujarat Diagnostics</a></li>
          <li><a href="/madhya-pradesh">Madhya Pradesh Diagnostics</a></li>
        </ul>
      </div>
      <div class="footer-col">
        <h3>Center Hours</h3>
        <div class="hours-badge">
          <p><strong>Radiology Desk:</strong> 24 Hours / 7 Days</p>
          <p><strong>Home Visits:</strong> 7:00 AM – 9:00 PM</p>
          <p><strong>Pathology:</strong> 6:30 AM – 10:00 PM</p>
        </div>
      </div>
    </div>
    <div class="footer-bottom">
      <div class="container footer-bottom-inner">
        <p>&copy; 2026 $($brand.name). Helpline: $($brand.phoneDisplay).</p>
        <div class="accreditation-badges">
          <span><i class="fa-solid fa-certificate"></i> NABL Partner Labs</span>
          <span><i class="fa-solid fa-radiation"></i> AERB Compliant</span>
        </div>
      </div>
    </div>
  </footer>
</body>
</html>
"@
}

$stateUrls = New-Object System.Collections.Generic.List[string]
$cityUrls = New-Object System.Collections.Generic.List[string]
$serviceUrls = New-Object System.Collections.Generic.List[string]

foreach ($st in $states) {
  $stSlug = $st.slug
  $stName = $st.name
  $stDir = Join-Path $locRoot $stSlug
  New-Item -ItemType Directory -Path $stDir -Force | Out-Null

  $stCities = @($st.cities)
  $stUrl = "$($brand.domain)/$stSlug"
  $stateUrls.Add($stUrl)

  # 1. State Hub Page: /<state>
  $stKeywords = Build-Keywords -locName $stName -stateName $stName -svc $null
  $stTitle = "Best Diagnostic Centre in $stName | MRI, CT, Blood Test & Home Care"
  $stDesc = "Book 1.5T/3T MRI, 128-Slice CT Scan, Pathology Lab, Blood Test, X-Ray, Ultrasound, ECG & Home Sample Collection across $stName. 2-4 hr verified reports. Call $($brand.phoneDisplay)."

  $cityCardsHtml = ($stCities | ForEach-Object {
    $c = $_
    $availSvcs = Get-AvailableServices $c
    $tierLabel = if ($c.tier -eq "full") { "Full Imaging &amp; Doorstep" } else { "Lab, X-Ray, USG, ECG &amp; Home Care" }
    @"
      <div class="prep-card-modern">
        <div class="prep-card-head">
          <div class="why-icon-badge why-icon-sky" style="margin-bottom:0;width:40px;height:40px;font-size:1rem;"><i class="fa-solid fa-city"></i></div>
          <h3><a href="/$stSlug/$($c.slug)">$($c.name) ($($c.district) Dist.)</a></h3>
        </div>
        <p style="font-size:0.86rem;color:#475569;margin-bottom:0.75rem;"><strong>Status:</strong> $tierLabel<br><strong>Areas:</strong> $($c.areas)</p>
        <div style="display:flex;gap:0.4rem;flex-wrap:wrap;margin-bottom:0.9rem;">
          $(($availSvcs | Select-Object -First 5 | ForEach-Object { "<a href='/$stSlug/$($c.slug)/$($_.slug)' class='subtest-pill'>$($_.name)</a>" }) -join "")
        </div>
        <a href="/$stSlug/$($c.slug)" class="btn btn-outline btn-sm">Explore $($c.name) &rarr;</a>
      </div>
"@
  }) -join "`n"

  $svcCardsHtml = ($services | ForEach-Object {
    $sv = $_
    @"
      <div class="why-card-modern">
        <div class="why-icon-badge why-icon-cyan"><i class="fa-solid fa-notes-medical"></i></div>
        <h3><a href="/$stSlug/$($sv.slug)">$($sv.name) in $stName</a></h3>
        <p>$($sv.summary)</p>
        <p style="margin-top:0.65rem;font-weight:700;color:#0284c7;">From $($sv.price) &bull; $($sv.mode)</p>
        <a href="/$stSlug/$($sv.slug)" class="btn btn-primary btn-sm" style="margin-top:0.75rem;">View $($sv.name) in $stName</a>
      </div>
"@
  }) -join "`n"

  $stBody = @"
  <section class="section-pad section-white">
    <div class="container">
      <div class="section-header text-center">
        <span class="section-tag tag-sky">$($st.type) Diagnostic Coverage</span>
        <h2 class="section-title">Diagnostic Services Available in $stName</h2>
        <p class="section-subtitle">Accredited partner radiology coordination &amp; doorstep lab sample collection across $($stCities.Count)+ key cities and districts in $stName.</p>
      </div>
      <div class="why-cards-grid">$svcCardsHtml</div>
    </div>
  </section>
  <section class="section-pad section-muted section-bordered">
    <div class="container">
      <div class="section-header text-center">
        <span class="section-tag tag-violet">District &amp; City Hubs</span>
        <h2 class="section-title">Cities &amp; Districts Covered in $stName</h2>
        <p class="section-subtitle">Select your city or district to view verified local services, preparation guidelines, and instant WhatsApp booking.</p>
      </div>
      <div class="prep-cards-grid">$cityCardsHtml</div>
    </div>
  </section>
  <section class="section-pad section-white">
    <div class="container">
      <h2 class="section-title" style="font-size:1.65rem;">Popular Diagnostic Searches in $stName</h2>
      <div class="subtest-pills" style="margin-top:1rem;">
        $(($stKeywords | ForEach-Object { "<span class='subtest-pill'>$(Escape-Html $_)</span>" }) -join "")
      </div>
    </div>
  </section>
"@

  $stBcHtml = "<a href='/'>Home</a> <i class='fa-solid fa-chevron-right'></i> <span class='current-page'>$stName</span>"
  $stBcJson = @"
{
  "@type": "BreadcrumbList",
  "itemListElement": [
    { "@type": "ListItem", "position": 1, "name": "Home", "item": "$($brand.domain)/" },
    { "@type": "ListItem", "position": 2, "name": "$stName", "item": "$stUrl" }
  ]
}
"@
  $stEntJson = @"
{
  "@type": ["DiagnosticLab", "MedicalBusiness"],
  "name": "$($brand.name) - $stName",
  "url": "$stUrl",
  "telephone": "$($brand.phone)",
  "email": "$($brand.email)",
  "priceRange": "₹399 - ₹6,999",
  "areaServed": { "@type": "State", "name": "$stName" }
}
"@
  $stFaqJson = @"
{
  "@type": "FAQPage",
  "mainEntity": [
    {
      "@type": "Question",
      "name": "How can I book a diagnostic test or home sample collection in ${stName}?",
      "acceptedAnswer": { "@type": "Answer", "text": "You can book online via Home Diagnostic & Imaging Center or call/WhatsApp +91 93044 97689 for 5-minute slot confirmation in $stName." }
    },
    {
      "@type": "Question",
      "name": "How fast are diagnostic reports delivered in ${stName}?",
      "acceptedAnswer": { "@type": "Answer", "text": "Most verified digital radiology and pathology reports are delivered within 2 to 4 hours via WhatsApp and email." }
    }
  ]
}
"@

  $stHtml = Render-PageHtml -Title $stTitle -Description $stDesc -KeywordsCsv ($stKeywords -join ", ") -CanonicalUrl $stUrl -OgImage "$($brand.domain)/hero.jpg" `
    -H1 "Diagnostic Centre &amp; Home Healthcare in $stName" -HeroTag "$stName ($($st.type)) &bull; $($st.region)" `
    -HeroSub "Book verified MRI Scan, 128-Slice CT, 4D Ultrasound, Digital X-Ray, 12-Lead ECG, and Blood Test home sample collection in $stName with transparent pricing." `
    -BreadcrumbHtml $stBcHtml -BreadcrumbSchemaJson $stBcJson -EntitySchemaJson $stEntJson -FaqSchemaJson $stFaqJson -MainBodyHtml $stBody
  [System.IO.File]::WriteAllText((Join-Path $locRoot "$stSlug.html"), $stHtml, $utf8NoBom)

  # 2. State-Service Pages: /<state>/<service>
  foreach ($svc in $services) {
    $svUrl = "$($brand.domain)/$stSlug/$($svc.slug)"
    $serviceUrls.Add($svUrl)
    $svKeywords = Build-Keywords -locName $stName -stateName $stName -svc $svc
    $svTitle = "$($svc.name) in $stName | Cost from $($svc.price) | Home Diagnostics"
    $svDesc = "Book $($svc.shortName) in $stName starting from $($svc.price). $($svc.mode) with 2-4 hr verified reports. Call $($brand.phoneDisplay) for instant appointment."
    $bookHref = "/?state=$([uri]::EscapeDataString($stName))&service=$([uri]::EscapeDataString($svc.bookingValue))#booking"

    $otherSvcsHtml = ($services | Where-Object { $_.slug -ne $svc.slug } | ForEach-Object {
      "<a href='/$stSlug/$($_.slug)' class='subtest-pill'>$($_.name) in $stName</a>"
    }) -join ""
    $cityLinksForSvc = ($stCities | Where-Object { (Get-AvailableServices $_).slug -contains $svc.slug } | ForEach-Object {
      "<a href='/$stSlug/$($_.slug)/$($svc.slug)' class='subtest-pill'>$($svc.name) in $($_.name)</a>"
    }) -join ""

    $svBody = @"
    <section class="section-pad section-white">
      <div class="container">
        <div class="about-grid-home">
          <div>
            <span class="section-tag tag-sky">$($svc.mode)</span>
            <h2 class="section-title">$($svc.shortName) Across $stName</h2>
            <p class="section-subtitle" style="margin-bottom:1rem;">$($svc.summary)</p>
            <p class="section-subtitle" style="margin-bottom:1.5rem;">Starting price: <strong>$($svc.price)</strong> &bull; Typical report turnaround: <strong>$($svc.turnaround)</strong>. All radiology scans are performed at NABL/AERB accredited partner centers upon valid doctor prescription.</p>
            <div style="display:flex;gap:0.75rem;flex-wrap:wrap;">
              <a href="$bookHref" class="btn btn-primary"><i class="fa-solid fa-calendar-check"></i> Book $($svc.name) in $stName</a>
              <a href="/$stSlug" class="btn btn-outline">All $stName Services</a>
            </div>
          </div>
          <div class="about-commitment-card">
            <h3 style="font-size:1.2rem;margin-bottom:0.85rem;"><i class="fa-solid fa-clipboard-check" style="color:#0284c7;"></i> Preparation &amp; Booking Info</h3>
            <p style="font-size:0.92rem;color:#475569;line-height:1.65;margin-bottom:1rem;">$($svc.prep)</p>
            <ul class="check-list-clean" style="margin-bottom:0;">
              <li><i class="fa-solid fa-check"></i> <span><strong>Helpline:</strong> $($brand.phoneDisplay) (24x7)</span></li>
              <li><i class="fa-solid fa-check"></i> <span><strong>Turnaround:</strong> $($svc.turnaround)</span></li>
              <li><i class="fa-solid fa-check"></i> <span><strong>Coverage:</strong> $stName partner &amp; doorstep slots</span></li>
            </ul>
          </div>
        </div>
      </div>
    </section>
    <section class="section-pad section-muted section-bordered">
      <div class="container">
        <h2 class="section-title" style="font-size:1.6rem;">$($svc.name) in Key $stName Cities</h2>
        <div class="subtest-pills" style="margin:1rem 0 2rem;">$cityLinksForSvc</div>
        <h2 class="section-title" style="font-size:1.6rem;">Other Diagnostic Services in $stName</h2>
        <div class="subtest-pills" style="margin:1rem 0 2rem;">$otherSvcsHtml</div>
        <h2 class="section-title" style="font-size:1.4rem;">Relevant Searches</h2>
        <div class="subtest-pills" style="margin-top:0.85rem;">
          $(($svKeywords | ForEach-Object { "<span class='subtest-pill'>$(Escape-Html $_)</span>" }) -join "")
        </div>
      </div>
    </section>
"@

    $svBcHtml = "<a href='/'>Home</a> <i class='fa-solid fa-chevron-right'></i> <a href='/$stSlug'>$stName</a> <i class='fa-solid fa-chevron-right'></i> <span class='current-page'>$($svc.name)</span>"
    $svBcJson = @"
{
  "@type": "BreadcrumbList",
  "itemListElement": [
    { "@type": "ListItem", "position": 1, "name": "Home", "item": "$($brand.domain)/" },
    { "@type": "ListItem", "position": 2, "name": "$stName", "item": "$stUrl" },
    { "@type": "ListItem", "position": 3, "name": "$($svc.name)", "item": "$svUrl" }
  ]
}
"@
    $svEntJson = @"
{
  "@type": "MedicalTest",
  "name": "$($svc.shortName) in $stName",
  "url": "$svUrl",
  "provider": {
    "@type": "DiagnosticLab",
    "name": "$($brand.name)",
    "telephone": "$($brand.phone)",
    "areaServed": { "@type": "State", "name": "$stName" }
  }
}
"@
    $svFaqJson = @"
{
  "@type": "FAQPage",
  "mainEntity": [
    {
      "@type": "Question",
      "name": "What is the starting price of $($svc.name) in ${stName}?",
      "acceptedAnswer": { "@type": "Answer", "text": "$($svc.shortName) in $stName starts from $($svc.price) with transparent partner pricing and zero hidden charges." }
    },
    {
      "@type": "Question",
      "name": "How do I prepare for $($svc.name)?",
      "acceptedAnswer": { "@type": "Answer", "text": "$($svc.prep)" }
    }
  ]
}
"@

    $svHtml = Render-PageHtml -Title $svTitle -Description $svDesc -KeywordsCsv ($svKeywords -join ", ") -CanonicalUrl $svUrl -OgImage "$($brand.domain)$($svc.image)" `
      -H1 "$($svc.shortName) in $stName" -HeroTag "$stName &bull; $($svc.mode)" `
      -HeroSub "Verified $($svc.shortName) in $stName starting from $($svc.price). $($svc.summary)" `
      -BreadcrumbHtml $svBcHtml -BreadcrumbSchemaJson $svBcJson -EntitySchemaJson $svEntJson -FaqSchemaJson $svFaqJson -MainBodyHtml $svBody
    [System.IO.File]::WriteAllText((Join-Path $stDir "$($svc.slug).html"), $svHtml, $utf8NoBom)
  }

  # 3. City Hub & City-Service Pages: /<state>/<city> and /<state>/<city>/<service>
  foreach ($city in $stCities) {
    $cSlug = $city.slug
    $cName = $city.name
    $cDist = $city.district
    $cDir = Join-Path $stDir $cSlug
    New-Item -ItemType Directory -Path $cDir -Force | Out-Null

    $cUrl = "$($brand.domain)/$stSlug/$cSlug"
    $cityUrls.Add($cUrl)
    $availSvcs = Get-AvailableServices $city

    $cKeywords = Build-Keywords -locName $cName -stateName $stName -svc $null
    $cTitle = "Diagnostic Centre in $cName, $stName | MRI, CT, Blood Test & Home Care"
    $cDesc = "Book Diagnostic Tests in $cName ($cDist District), $stName. Verified Pathology Lab, Blood Test Home Collection, Digital X-Ray, Ultrasound & ECG. Call $($brand.phoneDisplay)."

    $cSvcCards = ($availSvcs | ForEach-Object {
      $sv = $_
      @"
        <div class="why-card-modern">
          <div class="why-icon-badge why-icon-sky"><i class="fa-solid fa-stethoscope"></i></div>
          <h3><a href="/$stSlug/$cSlug/$($sv.slug)">$($sv.name) in $cName</a></h3>
          <p>$($sv.summary)</p>
          <p style="margin-top:0.6rem;font-weight:700;color:#0284c7;">From $($sv.price) &bull; $($sv.turnaround)</p>
          <a href="/$stSlug/$cSlug/$($sv.slug)" class="btn btn-primary btn-sm" style="margin-top:0.7rem;">View $($sv.name)</a>
        </div>
"@
    }) -join "`n"

    $tierNote = if ($city.tier -eq "essential") {
      "<p style='background:#fffbeb;border-left:4px solid #f59e0b;padding:0.9rem 1rem;border-radius:8px;color:#78350f;margin-top:1.5rem;'><strong>Regional Notice:</strong> In $cName ($cDist), Pathology Lab, Blood Sample Home Collection, X-Ray, Ultrasound, ECG &amp; Health Checkups are available locally. Specialized 1.5T/3T MRI &amp; 128-Slice CT slots are coordinated with the nearest regional partner imaging hub upon request.</p>"
    } else { "" }

    $cBody = @"
    <section class="section-pad section-white">
      <div class="container">
        <div class="section-header text-center">
          <span class="section-tag tag-sky">$cDist District, $stName</span>
          <h2 class="section-title">Verified Diagnostic Services in $cName</h2>
          <p class="section-subtitle">Local areas covered: <strong>$($city.areas)</strong>. Transparent fixed pricing with 2–4 hour verified digital reports.</p>
        </div>
        <div class="why-cards-grid">$cSvcCards</div>
        $tierNote
      </div>
    </section>
    <section class="section-pad section-muted section-bordered">
      <div class="container">
        <h2 class="section-title" style="font-size:1.55rem;">Popular Diagnostic Searches in $cName</h2>
        <div class="subtest-pills" style="margin-top:1rem;">
          $(($cKeywords | ForEach-Object { "<span class='subtest-pill'>$(Escape-Html $_)</span>" }) -join "")
        </div>
      </div>
    </section>
"@

    $cBcHtml = "<a href='/'>Home</a> <i class='fa-solid fa-chevron-right'></i> <a href='/$stSlug'>$stName</a> <i class='fa-solid fa-chevron-right'></i> <span class='current-page'>$cName</span>"
    $cBcJson = @"
{
  "@type": "BreadcrumbList",
  "itemListElement": [
    { "@type": "ListItem", "position": 1, "name": "Home", "item": "$($brand.domain)/" },
    { "@type": "ListItem", "position": 2, "name": "$stName", "item": "$stUrl" },
    { "@type": "ListItem", "position": 3, "name": "$cName", "item": "$cUrl" }
  ]
}
"@
    $cEntJson = @"
{
  "@type": ["DiagnosticLab", "MedicalBusiness"],
  "name": "$($brand.name) - $cName",
  "url": "$cUrl",
  "telephone": "$($brand.phone)",
  "priceRange": "₹399 - ₹6,999",
  "areaServed": { "@type": "City", "name": "$cName" }
}
"@
    $cFaqJson = @"
{
  "@type": "FAQPage",
  "mainEntity": [
    {
      "@type": "Question",
      "name": "Is home blood sample collection available in $cName, ${stName}?",
      "acceptedAnswer": { "@type": "Answer", "text": "Yes, sterile home blood sample collection, 12-lead ECG at home, and preventive health checkups are available across $cName ($($city.areas))." }
    }
  ]
}
"@

    $cHtml = Render-PageHtml -Title $cTitle -Description $cDesc -KeywordsCsv ($cKeywords -join ", ") -CanonicalUrl $cUrl -OgImage "$($brand.domain)/hero.jpg" `
      -H1 "Best Diagnostic Centre &amp; Home Tests in $cName, $stName" -HeroTag "$cName &bull; $cDist District, $stName" `
      -HeroSub "Book verified diagnostics in $cName ($($city.areas)) with accredited partner centers &amp; doorstep sample pickup. Call $($brand.phoneDisplay)." `
      -BreadcrumbHtml $cBcHtml -BreadcrumbSchemaJson $cBcJson -EntitySchemaJson $cEntJson -FaqSchemaJson $cFaqJson -MainBodyHtml $cBody
    [System.IO.File]::WriteAllText((Join-Path $stDir "$cSlug.html"), $cHtml, $utf8NoBom)

    # 4. City-Service Pages: /<state>/<city>/<service> (ONLY for verified available services!)
    foreach ($svc in $availSvcs) {
      $csUrl = "$($brand.domain)/$stSlug/$cSlug/$($svc.slug)"
      $serviceUrls.Add($csUrl)
      $csKeywords = Build-Keywords -locName $cName -stateName $stName -svc $svc
      $csTitle = "$($svc.name) in $cName, $stName | Price $($svc.price) | Home Diagnostics"
      $csDesc = "Book $($svc.shortName) in $cName ($cDist District), $stName from $($svc.price). Serving $($city.areas) with $($svc.mode) &amp; $($svc.turnaround) verified reports."
      $bookHref = "/?state=$([uri]::EscapeDataString($stName))&city=$([uri]::EscapeDataString($cName))&service=$([uri]::EscapeDataString($svc.bookingValue))#booking"

      $siblingSvcs = ($availSvcs | Where-Object { $_.slug -ne $svc.slug } | ForEach-Object {
        "<a href='/$stSlug/$cSlug/$($_.slug)' class='subtest-pill'>$($_.name) in $cName</a>"
      }) -join ""
      $nearbyCities = ($stCities | Where-Object { $_.slug -ne $cSlug -and ((Get-AvailableServices $_).slug -contains $svc.slug) } | ForEach-Object {
        "<a href='/$stSlug/$($_.slug)/$($svc.slug)' class='subtest-pill'>$($svc.name) in $($_.name)</a>"
      }) -join ""

      $csBody = @"
      <section class="section-pad section-white">
        <div class="container">
          <div class="about-grid-home">
            <div>
              <span class="section-tag tag-sky">$cName ($cDist District) &bull; $($svc.mode)</span>
              <h2 class="section-title">$($svc.shortName) in $cName</h2>
              <p class="section-subtitle" style="margin-bottom:1rem;">$($svc.summary)</p>
              <p class="section-subtitle" style="margin-bottom:1rem;"><strong>Service Areas in ${cName}:</strong> $($city.areas).</p>
              <p class="section-subtitle" style="margin-bottom:1.5rem;"><strong>Starting Price:</strong> $($svc.price) &bull; <strong>Report Delivery:</strong> $($svc.turnaround) via WhatsApp &amp; Email.</p>
              <div style="display:flex;gap:0.75rem;flex-wrap:wrap;">
                <a href="$bookHref" class="btn btn-primary"><i class="fa-solid fa-calendar-check"></i> Book $($svc.name) in $cName</a>
                <a href="/$stSlug/$cSlug" class="btn btn-outline">All $cName Tests</a>
              </div>
            </div>
            <div class="about-commitment-card">
              <h3 style="font-size:1.2rem;margin-bottom:0.85rem;"><i class="fa-solid fa-notes-medical" style="color:#0284c7;"></i> Scan Preparation &amp; Guidelines</h3>
              <p style="font-size:0.92rem;color:#475569;line-height:1.65;margin-bottom:1rem;">$($svc.prep)</p>
              <ul class="check-list-clean" style="margin-bottom:0;">
                <li><i class="fa-solid fa-check"></i> <span><strong>Coordination Desk:</strong> $($brand.phoneDisplay)</span></li>
                <li><i class="fa-solid fa-check"></i> <span><strong>Quality:</strong> NABL &amp; AERB Accredited Partners</span></li>
                <li><i class="fa-solid fa-check"></i> <span><strong>Pricing:</strong> Fixed transparent rates, zero hidden fees</span></li>
              </ul>
            </div>
          </div>
        </div>
      </section>
      <section class="section-pad section-muted section-bordered">
        <div class="container">
          <h2 class="section-title" style="font-size:1.55rem;">Other Available Services in $cName</h2>
          <div class="subtest-pills" style="margin:1rem 0 2rem;">$siblingSvcs</div>
          $(if ($nearbyCities) { "<h2 class='section-title' style='font-size:1.55rem;'>$($svc.name) in Other $stName Cities</h2><div class='subtest-pills' style='margin:1rem 0 2rem;'>$nearbyCities</div>" } else { "" })
          <h2 class="section-title" style="font-size:1.4rem;">Relevant Searches in $cName</h2>
          <div class="subtest-pills" style="margin-top:0.85rem;">
            $(($csKeywords | ForEach-Object { "<span class='subtest-pill'>$(Escape-Html $_)</span>" }) -join "")
          </div>
        </div>
      </section>
"@

      $csBcHtml = "<a href='/'>Home</a> <i class='fa-solid fa-chevron-right'></i> <a href='/$stSlug'>$stName</a> <i class='fa-solid fa-chevron-right'></i> <a href='/$stSlug/$cSlug'>$cName</a> <i class='fa-solid fa-chevron-right'></i> <span class='current-page'>$($svc.name)</span>"
      $csBcJson = @"
{
  "@type": "BreadcrumbList",
  "itemListElement": [
    { "@type": "ListItem", "position": 1, "name": "Home", "item": "$($brand.domain)/" },
    { "@type": "ListItem", "position": 2, "name": "$stName", "item": "$stUrl" },
    { "@type": "ListItem", "position": 3, "name": "$cName", "item": "$cUrl" },
    { "@type": "ListItem", "position": 4, "name": "$($svc.name)", "item": "$csUrl" }
  ]
}
"@
      $csEntJson = @"
{
  "@type": "MedicalTest",
  "name": "$($svc.shortName) in $cName, $stName",
  "url": "$csUrl",
  "provider": {
    "@type": "DiagnosticLab",
    "name": "$($brand.name)",
    "telephone": "$($brand.phone)",
    "areaServed": { "@type": "City", "name": "$cName" }
  }
}
"@
      $csFaqJson = @"
{
  "@type": "FAQPage",
  "mainEntity": [
    {
      "@type": "Question",
      "name": "How much does $($svc.name) cost in $cName, ${stName}?",
      "acceptedAnswer": { "@type": "Answer", "text": "$($svc.shortName) in $cName starts from $($svc.price) with verified digital reports in $($svc.turnaround)." }
    },
    {
      "@type": "Question",
      "name": "Which areas of $cName are covered?",
      "acceptedAnswer": { "@type": "Answer", "text": "Service coordination and doorstep collection cover $($city.areas) and nearby areas in $cDist District, $stName." }
    }
  ]
}
"@

      $csHtml = Render-PageHtml -Title $csTitle -Description $csDesc -KeywordsCsv ($csKeywords -join ", ") -CanonicalUrl $csUrl -OgImage "$($brand.domain)$($svc.image)" `
        -H1 "$($svc.shortName) in $cName, $stName" -HeroTag "$cName, $cDist District &bull; $($svc.mode)" `
        -HeroSub "Book $($svc.shortName) in $cName starting from $($svc.price). Serving $($city.areas) with $($svc.turnaround) digital reports." `
        -BreadcrumbHtml $csBcHtml -BreadcrumbSchemaJson $csBcJson -EntitySchemaJson $csEntJson -FaqSchemaJson $csFaqJson -MainBodyHtml $csBody
      [System.IO.File]::WriteAllText((Join-Path $cDir "$($svc.slug).html"), $csHtml, $utf8NoBom)
    }
  }
}

# 5. Generate Dynamic XML Sitemaps (Index + Main + States + Cities + Services)
function Write-UrlSetSitemap([string]$fileName, [string[]]$urls, [string]$freq, [string]$prio) {
  $sb = New-Object System.Text.StringBuilder
  [void]$sb.AppendLine('<?xml version="1.0" encoding="UTF-8"?>')
  [void]$sb.AppendLine('<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">')
  foreach ($u in $urls) {
    [void]$sb.AppendLine("  <url>")
    [void]$sb.AppendLine("    <loc>$(Escape-Xml $u)</loc>")
    [void]$sb.AppendLine("    <lastmod>$today</lastmod>")
    [void]$sb.AppendLine("    <changefreq>$freq</changefreq>")
    [void]$sb.AppendLine("    <priority>$prio</priority>")
    [void]$sb.AppendLine("  </url>")
  }
  [void]$sb.AppendLine('</urlset>')
  [System.IO.File]::WriteAllText((Join-Path $rootDir $fileName), $sb.ToString(), $utf8NoBom)
}

Write-UrlSetSitemap "sitemap-states.xml" $stateUrls.ToArray() "weekly" "0.9"
Write-UrlSetSitemap "sitemap-cities.xml" $cityUrls.ToArray() "weekly" "0.85"
Write-UrlSetSitemap "sitemap-services.xml" $serviceUrls.ToArray() "weekly" "0.8"

$mainSitemap = @"
<?xml version="1.0" encoding="UTF-8"?>
<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9"
        xmlns:image="http://www.google.com/schemas/sitemap-image/1.1">
  <url>
    <loc>$($brand.domain)/</loc>
    <lastmod>$today</lastmod>
    <changefreq>daily</changefreq>
    <priority>1.0</priority>
    <image:image><image:loc>$($brand.domain)/hero.jpg</image:loc><image:title>Home Diagnostic &amp; Imaging Center</image:title></image:image>
    <image:image><image:loc>$($brand.domain)/mri.jpg</image:loc><image:title>1.5T &amp; 3T Silent MRI Scan</image:title></image:image>
    <image:image><image:loc>$($brand.domain)/ct-scan.jpg</image:loc><image:title>128-Slice CT Scan</image:title></image:image>
    <image:image><image:loc>$($brand.domain)/ultrasound.jpg</image:loc><image:title>4D Ultrasound &amp; Color Doppler</image:title></image:image>
    <image:image><image:loc>$($brand.domain)/xray.jpg</image:loc><image:title>Digital &amp; Home X-Ray</image:title></image:image>
    <image:image><image:loc>$($brand.domain)/ecg.jpg</image:loc><image:title>12-Lead ECG at Home</image:title></image:image>
    <image:image><image:loc>$($brand.domain)/pathology.jpg</image:loc><image:title>NABL Pathology &amp; Blood Test</image:title></image:image>
  </url>
</urlset>
"@
[System.IO.File]::WriteAllText((Join-Path $rootDir "sitemap-main.xml"), $mainSitemap, $utf8NoBom)

$sitemapIndex = @"
<?xml version="1.0" encoding="UTF-8"?>
<sitemapindex xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">
  <sitemap>
    <loc>$($brand.domain)/sitemap-main.xml</loc>
    <lastmod>$today</lastmod>
  </sitemap>
  <sitemap>
    <loc>$($brand.domain)/sitemap-states.xml</loc>
    <lastmod>$today</lastmod>
  </sitemap>
  <sitemap>
    <loc>$($brand.domain)/sitemap-cities.xml</loc>
    <lastmod>$today</lastmod>
  </sitemap>
  <sitemap>
    <loc>$($brand.domain)/sitemap-services.xml</loc>
    <lastmod>$today</lastmod>
  </sitemap>
</sitemapindex>
"@
[System.IO.File]::WriteAllText((Join-Path $rootDir "sitemap.xml"), $sitemapIndex, $utf8NoBom)

if (-not $Quiet) {
  Write-Output "Generated State hubs: $($stateUrls.Count) | City hubs: $($cityUrls.Count) | Service pages: $($serviceUrls.Count) | Total SEO pages: $($stateUrls.Count + $cityUrls.Count + $serviceUrls.Count)"
}
