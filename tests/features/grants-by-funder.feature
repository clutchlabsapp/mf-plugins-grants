Feature: The "Grants by funder" screen shows and narrows the grants
  Staff pick a funder or status, or type to search. The figures and the table
  follow, and the grant with the earliest report deadline comes first.

  Background:
    Given today has at least 3 minutes left in UTC
    And I am logged in as the administrator
    And the plugin is turned on
    When I create a new Funder for every one of these:
      | Name              |
      | Harbor Foundation |
      | Rivera Foundation |
    And I create a new Grant for every one of these:
      | Name              | Funder            | Status   | Amount | Report deadline |
      | River Walk Meters | Rivera Foundation | Awarded  | 12000  | in 60 days      |
      | After-school Art  | Rivera Foundation | Awarded  | 500    | 10 days ago     |
      | Harbor Cleanup    | Harbor Foundation | Applied  | 400    | in 20 days      |
      | Harbor Book Drive | Harbor Foundation | Declined | 900    | in 5 days       |
    And I open the plugin's screen "overview"

  Scenario: Every grant is listed, and only awarded ones count as awarded
    Then I see the heading "Grants by funder"
    And the figure "Grants" is "4"
    And the figure "Awarded" is "$12,500"
    # After-school Art's deadline has passed, so it isn't the next one.
    And the figure "Next report due" is "in 5 days"
    And the screen lists:
      | Grant             | Funder            | Status   | Amount  | Report deadline |
      | After-school Art  | Rivera Foundation | awarded  | $500    | 10 days ago     |
      | Harbor Book Drive | Harbor Foundation | declined | $900    | in 5 days       |
      | Harbor Cleanup    | Harbor Foundation | applied  | $400    | in 20 days      |
      | River Walk Meters | Rivera Foundation | awarded  | $12,000 | in 60 days      |

  Scenario: Narrowing by funder, then by status, then clearing both
    When I choose "Harbor Foundation" from "Funder"
    Then the figure "Grants" is "2"
    And the figure "Awarded" is "$0"
    When I choose "Applied" from "Status"
    Then the screen lists:
      | Grant          | Funder            | Status  | Amount | Report deadline |
      | Harbor Cleanup | Harbor Foundation | applied | $400   | in 20 days      |
    And the figure "Next report due" is "in 20 days"
    When I choose "Awarded" from "Status"
    Then the figure "Grants" is "0"
    And the figure "Next report due" is "None"
    And I see "No grants match."
    When I click "Clear"
    Then the figure "Grants" is "4"

  Scenario: Searching for a grant by name
    When I type "Book" in "Search"
    Then the figure "Grants" is "1"
    And the screen lists:
      | Grant             | Funder            | Status   | Amount | Report deadline |
      | Harbor Book Drive | Harbor Foundation | declined | $900   | in 5 days       |
