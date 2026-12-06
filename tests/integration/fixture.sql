-- Test data of the DPCalendar plugin (ids 9140-9159), applied by ../SchuWeb-Sitemap/dev/test.sh -p after the core
-- fixture. Each case says what it guards. Calendars are categories of com_dpcalendar; the menu item limits the
-- calendars to the ones of this fixture (param ids). Events start relative to now: DPCalendar lists upcoming events.
-- "guest: no" = not for guests, the logged-in super user sees it.

SET @now   = UTC_TIMESTAMP();
SET @start = UTC_TIMESTAMP() + INTERVAL 30 DAY;
SET @end   = UTC_TIMESTAMP() + INTERVAL 30 DAY + INTERVAL 2 HOUR;
SET @comp  = (SELECT extension_id FROM #__extensions WHERE type = 'component' AND element = 'com_dpcalendar');

-- Calendars: 9140 public > 9143 public child; 9141 registered; 9142 unpublished
SET @c = (SELECT rgt FROM #__categories WHERE id = 1);
UPDATE #__categories SET rgt = @c + 8 WHERE id = 1;
INSERT INTO #__categories
    (id, parent_id, lft, rgt, level, path, extension, title, alias, description, published, access,
     params, metadata, created_time, modified_time, language)
VALUES
    (9140, 1,    @c,     @c + 3, 1, 'sw-dpc-public',              'com_dpcalendar', 'SW DPC Public',      'sw-dpc-public',      '', 1, 1, '{}', '{}', @now, @now, '*'),
    -- child calendar
    (9143, 9140, @c + 1, @c + 2, 2, 'sw-dpc-public/sw-dpc-child', 'com_dpcalendar', 'SW DPC Child',       'sw-dpc-child',       '', 1, 1, '{}', '{}', @now, @now, '*'),
    -- guest: no; XML: no (#dpcalendar access leak: the file is written by an admin)
    (9141, 1,    @c + 4, @c + 5, 1, 'sw-dpc-registered',          'com_dpcalendar', 'SW DPC Registered',  'sw-dpc-registered',  '', 1, 2, '{}', '{}', @now, @now, '*'),
    -- nobody (unpublished calendar)
    (9142, 1,    @c + 6, @c + 7, 1, 'sw-dpc-unpublished',         'com_dpcalendar', 'SW DPC Unpublished', 'sw-dpc-unpublished', '', 0, 1, '{}', '{}', @now, @now, '*');

-- Events (all in the public calendar 9140 unless stated)
INSERT INTO #__dpcalendar_events
    (id, catid, uid, original_id, title, alias, start_date, end_date, show_end_time, all_day, color, url,
     state, access, access_content, language, created, modified, publish_up, publish_down)
VALUES
    (9140, 9140, '', 0, 'SW Event Public',       'sw-event-public',       @start, @end, 1, 0, '', '', 1, 1, 1, '*', @now, @now, NULL, NULL),
    -- guest: no (registered)
    (9141, 9140, '', 0, 'SW Event Registered',   'sw-event-registered',   @start, @end, 1, 0, '', '', 1, 2, 1, '*', @now, @now, NULL, NULL),
    -- nobody (unpublished)
    (9142, 9140, '', 0, 'SW Event Unpublished',  'sw-event-unpublished',  @start, @end, 1, 0, '', '', 0, 1, 1, '*', @now, @now, NULL, NULL),
    -- nobody (publish up in the future)
    (9143, 9140, '', 0, 'SW Event Future',       'sw-event-future',       @start, @end, 1, 0, '', '', 1, 1, 1, '*', @now, @now, '2030-01-01 00:00:00', NULL),
    -- nobody (publish down in the past)
    (9144, 9140, '', 0, 'SW Event Expired',      'sw-event-expired',      @start, @end, 1, 0, '', '', 1, 1, 1, '*', @now, @now, NULL, '2020-01-01 00:00:00'),
    -- guest: no (public event in the registered calendar)
    (9145, 9141, '', 0, 'SW Event In Reg Cal',   'sw-event-in-reg-cal',   @start, @end, 1, 0, '', '', 1, 1, 1, '*', @now, @now, NULL, NULL),
    -- nobody (in the unpublished calendar)
    (9146, 9142, '', 0, 'SW Event In Unpub Cal', 'sw-event-in-unpub-cal', @start, @end, 1, 0, '', '', 1, 1, 1, '*', @now, @now, NULL, NULL),
    -- past event (ended a month ago): DPCalendar's events model only lists events from now on
    (9147, 9140, '', 0, 'SW Event Past',         'sw-event-past',         @now - INTERVAL 30 DAY, @now - INTERVAL 30 DAY + INTERVAL 2 HOUR, 1, 0, '', '', 1, 1, 1, '*', @now, @now, NULL, NULL),
    -- event in the child calendar
    (9148, 9143, '', 0, 'SW Event In Child',     'sw-event-in-child',     @start, @end, 1, 0, '', '', 1, 1, 1, '*', @now, @now, NULL, NULL);

-- Menu 'swtest-dpcalendar': one calendar menu item for the calendars of this fixture
INSERT INTO #__menu_types (id, asset_id, menutype, title, description, client_id)
VALUES (9140, 0, 'swtest-dpcalendar', 'SW Test DPCalendar', 'SchuWeb Sitemap integration test (DPCalendar plugin)', 0);

SET @m = (SELECT rgt FROM #__menu WHERE id = 1);
UPDATE #__menu SET rgt = @m + 2 WHERE id = 1;
INSERT INTO #__menu
    (id, menutype, title, alias, path, link, type, published, parent_id, level, component_id,
     browserNav, access, img, params, lft, rgt, home, language, client_id)
VALUES
    (9140, 'swtest-dpcalendar', 'SW DPCalendar', 'sw-dpcalendar-menu', 'sw-dpcalendar-menu',
     'index.php?option=com_dpcalendar&view=calendar', 'component', 1, 1, 1, @comp,
     0, 1, '', '{"ids":["9140","9141","9142","9143"]}', @m, @m + 1, 0, '*', 0);

INSERT INTO #__schuweb_sitemap
    (id, title, alias, introtext, attribs, selections, excluded_items, is_default, state, access, created)
VALUES
    (9140, 'SW Test DPCalendar', 'swtest-dpcalendar', '',
     '{"showintro":"1","show_menutitle":"1","classname":"","columns":"","remove_duplicate":"0","remove_duplicate_menu":"0","include_link":"1","compress_xml":"0","xmlLastMod":"1","xmlInsertChangeFreq":"1","xmlInsertPriority":"1","news_publication_name":"SW Test"}',
     '{"swtest-dpcalendar":{"enabled":"1","order":"1","priority":"0.5","changefreq":"weekly"}}', '', 0, 1, 1, @now);

INSERT INTO #__scheduler_tasks
    (id, asset_id, title, type, execution_rules, cron_rules, state, params, priority, ordering,
     cli_exclusive, created, created_by, next_execution)
VALUES
    (9140, 0, 'SW Test DPCalendar', 'schuweb.sitemap.update', '{"rule-type":"manual"}', '{"type":"manual","exp":""}', 1,
     '{"sitemap":9140,"type":["sitemap"]}', 0, 0, 0, @now, 0, NULL);
