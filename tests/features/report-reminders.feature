Feature: Grant Tracking logs the reports due soon
  Once a day, the plugin writes a line in its log for each report due in the
  next two weeks. The test runs the job now, as an administrator can.

  Scenario: Only reports due in the next two weeks are logged
    Given today has at least 3 minutes left in UTC
    And I am logged in as the administrator
    And the plugin is turned on
    When I create a new Grant for every one of these:
      | Name              | Report deadline |
      | Harbor Book Drive | in 5 days       |
      | River Walk Meters | in 60 days      |
      | After-school Art  | 10 days ago     |
    And I run the plugin's scheduled job "remindDeadlines" now
    Then the plugin's log says 'Report for "Harbor Book Drive" is due {in 5 days}'
    And the plugin's log doesn't mention "River Walk Meters"
    And the plugin's log doesn't mention "After-school Art"
