Feature: The "Grants by status" screen shows the grants as a kanban board
  Each status has a column, and each grant is a card in one of them. Picking
  another status on a card saves the grant and moves the card.

  Background:
    Given today has at least 3 minutes left in UTC
    And I am logged in as the administrator
    And the plugin is turned on

  Scenario: Each grant is a card in its status's column
    When I create a new Funder:
      | Name | Rivera Foundation |
    And I create a new Grant for every one of these:
      | Name              | Funder            | Status  | Amount | Report deadline |
      | River Walk Meters | Rivera Foundation | Awarded | 12000  | in 60 days      |
      | After-school Art  | Rivera Foundation | Awarded | 500    | 10 days ago     |
      | Harbor Cleanup    |                   | Applied |        |                 |
    And I open the plugin's screen "board"
    Then I see the heading "Grants by status"
    And the board shows:
      | Applied (1)    | Awarded (2)       | Declined (0) |
      | Harbor Cleanup | After-school Art  |              |
      |                | River Walk Meters |              |
    And the card "River Walk Meters" says "Rivera Foundation"
    And the card "River Walk Meters" says "$12,000"
    And the card "River Walk Meters" says "Report due {in 60 days}"
    And the board's columns are level, side by side and the same size
    When I open the card "River Walk Meters"
    Then I see the heading "River Walk Meters"

  Scenario: Picking a status moves the card and saves the grant
    When I create a new Grant for every one of these:
      | Name              | Status  | Amount |
      | Harbor Cleanup    | Applied | 400    |
      | Harbor Book Drive | Applied | 900    |
    And I open the plugin's screen "board"
    And I pick the status "Declined" on the card "Harbor Cleanup"
    Then the board shows:
      | Applied (1)       | Awarded (0) | Declined (1)   |
      | Harbor Book Drive |             | Harbor Cleanup |
    And the board's columns are level, side by side and the same size
    When I open the plugin's screen "overview"
    And I choose "Declined" from "Status"
    Then the screen lists:
      | Grant          | Funder | Status   | Amount | Report deadline |
      | Harbor Cleanup |        | declined | $400   |                 |

  Scenario: A move that the plugin's checks refuse leaves the card where it was
    When I create a new Grant:
      | Name   | Harbor Cleanup |
      | Status | Applied        |
    And I open the plugin's screen "board"
    And I pick the status "Awarded" on the card "Harbor Cleanup"
    Then I see "Harbor Cleanup wasn't moved. Enter the amount awarded"
    And the board shows:
      | Applied (1)    | Awarded (0) | Declined (0) |
      | Harbor Cleanup |             |              |
    And the card "Harbor Cleanup" has the status "Applied"

  Scenario: Grants with no status get a column, and long names still fit
    When I create a new Grant for every one of these:
      | Name                                              | Status   | Amount |
      | Neighborhood Watershed Restoration and Monitoring |          | 1200   |
      | Harbor Cleanup                                    | Applied  | 400    |
      | River Walk Meters                                 | Awarded  | 12000  |
      | Harbor Book Drive                                 | Declined | 900    |
    And I open the plugin's screen "board"
    Then the board shows:
      | No status (1)            | Applied (1)    | Awarded (1)       | Declined (1)      |
      | Neighborhood Waters…     | Harbor Cleanup | River Walk Meters | Harbor Book Drive |
    And the board's columns are level, side by side and the same size
