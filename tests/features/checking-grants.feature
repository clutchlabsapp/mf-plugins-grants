Feature: Grant Tracking checks each grant before it is saved
  A grant's amount must be more than zero. An awarded grant needs an amount,
  and gets a report deadline 90 days out if it has none.

  Background:
    Given today has at least 3 minutes left in UTC
    And I am logged in as the administrator
    And the plugin is turned on

  Scenario: An amount of zero is refused
    Then MissionFlow refuses a new Grant, saying "A grant's amount must be more than zero":
      | Name   | Harbor Cleanup |
      | Amount | 0              |
      | Status | Applied        |

  Scenario: An awarded grant must say how much was awarded
    Then MissionFlow refuses a new Grant, saying "Enter the amount awarded":
      | Name   | River Walk Meters |
      | Status | Awarded           |

  Scenario: A grant applied for can leave its amount blank
    When I create a new Grant:
      | Name   | Harbor Cleanup |
      | Status | Applied        |
    And I open the plugin's screen "overview"
    Then the screen lists:
      | Grant          | Funder | Status  | Amount | Report deadline |
      | Harbor Cleanup |        | applied |        |                 |

  Scenario: An awarded grant gets a report deadline, unless it has one
    When I create a new Grant for every one of these:
      | Name              | Status  | Amount | Report deadline |
      | River Walk Meters | Awarded | 1200   |                 |
      | Harbor Cleanup    | Awarded | 400    | in 20 days      |
    And I open the plugin's screen "overview"
    Then the screen lists:
      | Grant             | Funder | Status  | Amount | Report deadline |
      | Harbor Cleanup    |        | awarded | $400   | in 20 days      |
      | River Walk Meters |        | awarded | $1,200 | in 90 days      |
