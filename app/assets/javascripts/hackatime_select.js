(function () {
  function initHackatimeSelect(root) {
    if (root.dataset.hackatimeInitialized === "true") return;
    root.dataset.hackatimeInitialized = "true";

    var pills = root.querySelector("[data-hackatime-pills]");
    var search = root.querySelector("[data-hackatime-search]");
    var dropdown = root.querySelector("[data-hackatime-dropdown]");
    if (!pills || !search || !dropdown) return;

    var options = Array.prototype.slice.call(
      dropdown.querySelectorAll("[data-hackatime-option]")
    );

    function selectedIds() {
      return Array.prototype.slice
        .call(pills.querySelectorAll("[data-hackatime-pill]"))
        .map(function (pill) {
          return String(pill.dataset.projectId);
        });
    }

    function syncOptions() {
      var selected = selectedIds();
      var query = search.value.trim().toLowerCase();

      options.forEach(function (option) {
        var id = String(option.dataset.projectId);
        var name = String(option.dataset.projectName || "").toLowerCase();
        var isSelected = selected.indexOf(id) !== -1;
        var matches = query === "" || name.indexOf(query) !== -1;

        option.disabled = isSelected;
        option.classList.toggle("is-selected", isSelected);
        option.hidden = !matches || isSelected;
      });

      var anyVisible = options.some(function (option) {
        return !option.hidden;
      });

      var noMatches = dropdown.querySelector("[data-hackatime-no-matches]");
      if (noMatches) {
        noMatches.hidden = anyVisible || options.length === 0;
      }

      dropdown.classList.toggle("is-open", document.activeElement === search || root.contains(document.activeElement));
    }

    function addPill(id, name) {
      if (selectedIds().indexOf(String(id)) !== -1) return;

      var pill = document.createElement("span");
      pill.className = "hackatime-pill";
      pill.dataset.hackatimePill = "true";
      pill.dataset.projectId = String(id);

      var label = document.createElement("span");
      label.className = "hackatime-pill__label";
      label.textContent = name;

      var remove = document.createElement("button");
      remove.type = "button";
      remove.className = "hackatime-pill__remove";
      remove.dataset.hackatimeRemove = "true";
      remove.setAttribute("aria-label", "Remove " + name);
      remove.innerHTML = '<svg width="14" height="14" viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" aria-hidden="true" focusable="false"><path d="M18 6 6 18M6 6l12 12"></path></svg>';

      var input = document.createElement("input");
      input.type = "hidden";
      input.name = "project[hackatime_project_ids][]";
      input.value = String(id);

      pill.appendChild(label);
      pill.appendChild(remove);
      pill.appendChild(input);
      pills.appendChild(pill);

      search.value = "";
      syncOptions();
      search.focus();
    }

    function removePill(pill) {
      if (!pill) return;
      pill.remove();
      syncOptions();
    }

    search.addEventListener("focus", function () {
      dropdown.classList.add("is-open");
      syncOptions();
    });

    search.addEventListener("input", function () {
      dropdown.classList.add("is-open");
      syncOptions();
    });

    search.addEventListener("keydown", function (event) {
      if (event.key === "Escape") {
        dropdown.classList.remove("is-open");
        search.blur();
        return;
      }

      if (event.key === "Enter") {
        var firstVisible = options.find(function (option) {
          return !option.hidden && !option.disabled;
        });
        if (firstVisible) {
          event.preventDefault();
          addPill(firstVisible.dataset.projectId, firstVisible.dataset.projectName);
        }
      }
    });

    dropdown.addEventListener("mousedown", function (event) {
      // Keep focus on the search input so click can register.
      if (event.target.closest("[data-hackatime-option]")) {
        event.preventDefault();
      }
    });

    dropdown.addEventListener("click", function (event) {
      var option = event.target.closest("[data-hackatime-option]");
      if (!option || option.disabled || option.hidden) return;
      addPill(option.dataset.projectId, option.dataset.projectName);
    });

    pills.addEventListener("click", function (event) {
      var remove = event.target.closest("[data-hackatime-remove]");
      if (!remove) return;
      removePill(remove.closest("[data-hackatime-pill]"));
    });

    document.addEventListener("click", function (event) {
      if (root.contains(event.target)) return;
      dropdown.classList.remove("is-open");
    });

    syncOptions();
  }

  function init() {
    var nodes = document.querySelectorAll("[data-hackatime-select]");
    Array.prototype.forEach.call(nodes, initHackatimeSelect);
  }

  if (!window.__hackatimeSelectBound) {
    window.__hackatimeSelectBound = true;
    document.addEventListener("DOMContentLoaded", init);
    document.addEventListener("turbo:load", init);
  }

  if (document.readyState === "loading") {
    // DOMContentLoaded will handle it.
  } else {
    init();
  }
})();
