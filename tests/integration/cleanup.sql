-- Removes the test data of fixture.sql (ids 9140-9159). The core cleanup.sql shrinks the nested set roots.
DELETE FROM #__scheduler_tasks WHERE id BETWEEN 9140 AND 9159;
DELETE FROM #__schuweb_sitemap WHERE id BETWEEN 9140 AND 9159;
DELETE FROM #__menu WHERE id BETWEEN 9140 AND 9159;
DELETE FROM #__menu_types WHERE id BETWEEN 9140 AND 9159;
DELETE FROM #__dpcalendar_events WHERE id BETWEEN 9140 AND 9159;
DELETE FROM #__categories WHERE id BETWEEN 9140 AND 9159;
