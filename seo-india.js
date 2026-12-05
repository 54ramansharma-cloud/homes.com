(function () {
  let seoData = null;

  function applyQueryBookingPrefill() {
    const params = new URLSearchParams(window.location.search);
    const stateParam = params.get('state');
    const cityParam = params.get('city');
    const serviceParam = params.get('service');

    if (!stateParam && !cityParam && !serviceParam) return;

    const stateEl = document.getElementById('quickState');
    const cityEl = document.getElementById('quickCity');
    const serviceEl = document.getElementById('serviceSelect');

    if (stateEl && stateParam) {
      for (let i = 0; i < stateEl.options.length; i++) {
        if (stateEl.options[i].value.toLowerCase() === stateParam.toLowerCase()) {
          stateEl.selectedIndex = i;
          break;
        }
      }
    }
    if (cityEl && cityParam) {
      cityEl.value = cityParam;
    }
    if (serviceEl && serviceParam && typeof window.selectQuickTest === 'function') {
      window.selectQuickTest(serviceParam);
    }
    if (window.location.hash === '#booking') {
      const bookingSec = document.getElementById('booking');
      if (bookingSec) {
        setTimeout(() => bookingSec.scrollIntoView({ behavior: 'smooth' }), 150);
      }
    }
  }

  function getAvailableServices(data, cityObj) {
    if (!data || !Array.isArray(data.services)) return [];
    if (!cityObj || cityObj.tier === 'full') return data.services;
    return data.services.filter((svc) => !svc.requiresMajorCenter);
  }

  function renderExplorer(data, stateSlug, citySlug) {
    const stateSel = document.getElementById('seoStateSelect');
    const citySel = document.getElementById('seoCitySelect');
    const summaryEl = document.getElementById('seoLocationSummary');
    const cardsEl = document.getElementById('seoLocationServicesGrid');
    const stateLinkEl = document.getElementById('seoStatePageLink');
    const cityLinkEl = document.getElementById('seoCityPageLink');
    if (!stateSel || !citySel || !cardsEl || !summaryEl) return;

    const states = data.states || [];
    const activeState = states.find((s) => s.slug === stateSlug) || states[0];
    if (!activeState) return;

    const cities = activeState.cities || [];
    citySel.innerHTML = '<option value="">All Major Cities / Districts in ' + activeState.name + '</option>';
    cities.forEach((c) => {
      const opt = document.createElement('option');
      opt.value = c.slug;
      opt.textContent = c.name + (c.district && c.district !== c.name ? ' (' + c.district + ' Dist.)' : '');
      if (c.slug === citySlug) opt.selected = true;
      citySel.appendChild(opt);
    });

    const activeCity = cities.find((c) => c.slug === citySlug) || null;
    const services = getAvailableServices(data, activeCity);

    if (stateLinkEl) {
      stateLinkEl.href = '/' + activeState.slug;
      stateLinkEl.innerHTML = '<i class="fa-solid fa-map"></i> View ' + activeState.name + ' Page';
    }
    if (cityLinkEl) {
      if (activeCity) {
        cityLinkEl.style.display = 'inline-flex';
        cityLinkEl.href = '/' + activeState.slug + '/' + activeCity.slug;
        cityLinkEl.innerHTML = '<i class="fa-solid fa-city"></i> View ' + activeCity.name + ' Page';
      } else {
        cityLinkEl.style.display = 'none';
      }
    }

    if (activeCity) {
      const tierMsg = activeCity.tier === 'full'
        ? 'Full Diagnostic Imaging (1.5T/3T MRI, 128-Slice CT, 4D USG, X-Ray) &amp; Doorstep Home Care available via accredited partner coordination.'
        : 'Verified Pathology Lab, Blood Sample Home Collection, X-Ray, Ultrasound, ECG at Home &amp; Health Checkup available. Advanced MRI/CT coordinated via regional partner hubs.';
      summaryEl.innerHTML =
        '<strong><i class="fa-solid fa-location-dot"></i> ' + activeCity.name + ', ' + activeCity.district + ' District, ' + activeState.name + '</strong>' +
        '<span>Coverage Areas: ' + activeCity.areas + ' &bull; ' + tierMsg + '</span>';
    } else {
      const cityLinks = cities.map((c) =>
        '<a href="/' + activeState.slug + '/' + c.slug + '" class="seo-city-pill">' + c.name + ' (' + c.district + ')</a>'
      ).join('');
      summaryEl.innerHTML =
        '<strong><i class="fa-solid fa-map-location-dot"></i> ' + activeState.name + ' (' + activeState.type + ' &bull; ' + activeState.region + ')</strong>' +
        '<span>Select a District/City or explore dedicated hubs:</span>' +
        '<div class="seo-city-pills-row">' + cityLinks + '</div>';
    }

    cardsEl.innerHTML = services.map((svc) => {
      const targetUrl = activeCity
        ? '/' + activeState.slug + '/' + activeCity.slug + '/' + svc.slug
        : '/' + activeState.slug + '/' + svc.slug;
      const locLabel = activeCity ? activeCity.name : activeState.name;
      const bookUrl = '?state=' + encodeURIComponent(activeState.name) +
        (activeCity ? '&city=' + encodeURIComponent(activeCity.name) : '') +
        '&service=' + encodeURIComponent(svc.bookingValue) + '#booking';

      return (
        '<div class="seo-service-item">' +
          '<div class="seo-service-top">' +
            '<span class="seo-mode-badge">' + svc.mode + '</span>' +
            '<span class="seo-price-tag">From ' + svc.price + '</span>' +
          '</div>' +
          '<h3>' + svc.name + ' in ' + locLabel + '</h3>' +
          '<p>' + svc.summary + '</p>' +
          '<div class="seo-service-meta"><i class="fa-regular fa-clock"></i> Report: ' + svc.turnaround + '</div>' +
          '<div class="seo-service-actions">' +
            '<a href="' + targetUrl + '" class="btn btn-outline btn-sm">Details &amp; Guide</a>' +
            '<a href="' + bookUrl + '" class="btn btn-primary btn-sm" onclick="prefillBookingFromExplorer(\'' +
              activeState.name.replace(/'/g, "\\'") + '\', \'' +
              (activeCity ? activeCity.name.replace(/'/g, "\\'") : '') + '\', \'' +
              svc.bookingValue.replace(/'/g, "\\'") + '\')">Book Now</a>' +
          '</div>' +
        '</div>'
      );
    }).join('');
  }

  window.prefillBookingFromExplorer = function (stateName, cityName, serviceVal) {
    const stateEl = document.getElementById('quickState');
    const cityEl = document.getElementById('quickCity');
    if (stateEl && stateName) {
      for (let i = 0; i < stateEl.options.length; i++) {
        if (stateEl.options[i].value.toLowerCase() === stateName.toLowerCase()) {
          stateEl.selectedIndex = i;
          break;
        }
      }
    }
    if (cityEl && cityName) cityEl.value = cityName;
    if (typeof window.selectQuickTest === 'function') {
      window.selectQuickTest(serviceVal);
    }
  };

  function initExplorer(data) {
    seoData = data;
    const stateSel = document.getElementById('seoStateSelect');
    const citySel = document.getElementById('seoCitySelect');
    const dirEl = document.getElementById('seoStatesDirectory');
    if (!stateSel || !citySel) return;

    stateSel.innerHTML = '';
    data.states.forEach((st) => {
      const opt = document.createElement('option');
      opt.value = st.slug;
      opt.textContent = st.name + ' (' + st.type + ')';
      if (st.slug === 'uttar-pradesh') opt.selected = true;
      stateSel.appendChild(opt);
    });

    if (dirEl) {
      const chips = data.states.map((st) =>
        '<a href="/' + st.slug + '" class="seo-state-chip">' +
        (st.slug === 'maharashtra' ? 'Mumbai (Maharashtra)' : st.name) + '</a>'
      );
      chips.splice(3, 0, '<a href="/uttar-pradesh/noida" class="seo-state-chip">Noida (UP)</a>');
      dirEl.innerHTML = chips.join('');
    }

    stateSel.addEventListener('change', () => {
      renderExplorer(seoData, stateSel.value, '');
    });

    citySel.addEventListener('change', () => {
      renderExplorer(seoData, stateSel.value, citySel.value);
    });

    renderExplorer(data, stateSel.value || 'uttar-pradesh', '');
  }

  document.addEventListener('DOMContentLoaded', () => {
    applyQueryBookingPrefill();

    if (document.getElementById('seoStateSelect')) {
      fetch('/india-locations.json')
        .then((res) => res.json())
        .then(initExplorer)
        .catch(() => {});
    }
  });
})();
