<script>
(function () {
  function initCategoryCollapse() {
    var page = document.querySelector('.category-all-page');
    if (!page || page.dataset.collapseReady === 'true') return;
    page.dataset.collapseReady = 'true';

    var items = page.querySelectorAll('.category-list-item');
    var collapsibleItems = [];

    items.forEach(function (item) {
      var childList = item.querySelector(':scope > .category-list-child');
      var link = item.querySelector(':scope > .category-list-link');
      if (!link) return;

      if (childList) {
        item.classList.add('has-children');
        collapsibleItems.push(item);

        var btn = document.createElement('button');
        btn.type = 'button';
        btn.className = 'category-toggle';
        btn.setAttribute('aria-label', '展开或折叠子分类');
        btn.setAttribute('aria-expanded', 'false');
        btn.innerHTML = '<span class="category-toggle-arrow">▸</span>';

        btn.addEventListener('click', function (e) {
          e.stopPropagation();
          var expanded = item.classList.toggle('is-expanded');
          btn.setAttribute('aria-expanded', String(expanded));
          syncToggleAllButton();
        });

        item.insertBefore(btn, link);

        // 点击卡片非链接区域也能展开/折叠
        item.addEventListener('click', function (e) {
          if (e.target.closest('a') || e.target.closest('.category-toggle')) return;
          if (e.target.closest('.category-list-child') && e.target.closest('.category-list-item') !== item) return;
          var expanded = item.classList.toggle('is-expanded');
          btn.setAttribute('aria-expanded', String(expanded));
          syncToggleAllButton();
        });
      } else if (item.parentElement && item.parentElement.classList.contains('category-list')) {
        // 无子分类的一级分类加占位，保持标题左对齐
        var spacer = document.createElement('span');
        spacer.className = 'category-toggle-spacer';
        spacer.setAttribute('aria-hidden', 'true');
        item.insertBefore(spacer, link);
      }
    });

    if (collapsibleItems.length === 0) return;

    // 顶部「展开全部 / 折叠全部」控制按钮
    var controls = document.createElement('div');
    controls.className = 'category-collapse-controls';

    var toggleAllBtn = document.createElement('button');
    toggleAllBtn.type = 'button';
    toggleAllBtn.className = 'category-toggle-all';
    toggleAllBtn.textContent = '展开全部';

    function syncToggleAllButton() {
      var allExpanded = collapsibleItems.every(function (el) {
        return el.classList.contains('is-expanded');
      });
      toggleAllBtn.textContent = allExpanded ? '折叠全部' : '展开全部';
    }

    toggleAllBtn.addEventListener('click', function () {
      var allExpanded = collapsibleItems.every(function (el) {
        return el.classList.contains('is-expanded');
      });
      var nextState = !allExpanded;
      collapsibleItems.forEach(function (el) {
        el.classList.toggle('is-expanded', nextState);
        var btn = el.querySelector(':scope > .category-toggle');
        if (btn) btn.setAttribute('aria-expanded', String(nextState));
      });
      syncToggleAllButton();
    });

    controls.appendChild(toggleAllBtn);

    var categoryAll = page.querySelector('.category-all');
    if (categoryAll) {
      categoryAll.insertBefore(controls, categoryAll.firstChild);
    }

    page.classList.add('category-collapsible-ready');
  }

  if (document.readyState === 'loading') {
    document.addEventListener('DOMContentLoaded', initCategoryCollapse);
  } else {
    initCategoryCollapse();
  }
  document.addEventListener('pjax:success', initCategoryCollapse);
})();
</script>
