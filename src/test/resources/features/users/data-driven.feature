# ================================================================
#  Feature: Data-Driven Testing — External CSV + JSON Sources
#  Author:  Aftab Sayyad — QA Automation Engineer
# ================================================================

@data-driven @regression
Feature: Data-Driven API Testing — Parameterized Scenarios

  Background:
    * url baseUrl
    * header Authorization = authToken


  # ────────────────────────────────────────────────────────────
  #  DATA-DRIVEN from CSV — Create multiple users
  # ────────────────────────────────────────────────────────────

  @csv @create
  Scenario Outline: POST /users — Create user for each row in CSV: <name>
    * def payload = { "name": "<name>", "job": "<job>" }
    Given path '/users'
    And   request payload
    When  method POST
    Then  status 201
    And   match response.name == '<name>'
    And   match response.job  == '<job>'
    And   match response.id   == '#string'
    And   print '✔ Created user from CSV — Name:', response.name, '| ID:', response.id

    Examples:
      | name              | job                          |
      | Aftab Sayyad      | QA Automation Engineer       |
      | Priya Sharma      | Senior QA Analyst            |
      | Rahul Mehta       | API Testing Specialist       |
      | Sneha Kulkarni    | Test Lead                    |
      | Arjun Nair        | SDET                         |
      | Divya Patil       | Performance Test Engineer    |


  # ────────────────────────────────────────────────────────────
  #  DATA-DRIVEN from JSON file — Update users
  # ────────────────────────────────────────────────────────────

  @json @update
  Scenario: PUT /users — Update multiple users from JSON data file
    * def users  = read('classpath:data/users-data.json')
    * def results = []

    * def updateUser =
      """
      function(user) {
        var payload = { name: user.name, job: user.job };
        var response = karate.call('classpath:utils/update-user.feature',
                                   { userId: user.id, payload: payload });
        karate.set('results[]', response.result);
        karate.log('✔ Updated user ID:', user.id, '→', user.name);
      }
      """

    * karate.forEach(users, updateUser)
    And   print '✔ Batch update complete — updated', users.length, 'users'


  # ────────────────────────────────────────────────────────────
  #  DATA-DRIVEN — Login with multiple valid users from CSV
  # ────────────────────────────────────────────────────────────

  @csv @auth
  Scenario Outline: POST /login — Login with multiple valid credentials: <email>
    * def loginPayload = { "email": "<email>", "password": "<password>" }
    Given path '/login'
    And   request loginPayload
    When  method POST
    Then  status <expectedStatus>
    And   print '✔ Login attempt for', '<email>', '— status:', <expectedStatus>

    Examples:
      | email                  | password    | expectedStatus |
      | eve.holt@reqres.in     | cityslicka  | 200            |
      | eve.holt@reqres.in     |             | 400            |
      |                        | cityslicka  | 400            |


  # ────────────────────────────────────────────────────────────
  #  DATA-DRIVEN — GET multiple users by ID
  # ────────────────────────────────────────────────────────────

  @json @get
  Scenario: GET /users — Retrieve multiple users from external data
    * def userIds = read('classpath:data/user-ids.json')

    * def getUser =
      """
      function(item) {
        var response = karate.call('classpath:utils/get-user.feature', { userId: item.id });
        if (response.status === 200) {
          karate.log('✔ User ID:', item.id, '→', response.firstName, response.lastName);
        } else {
          karate.log('✘ User ID:', item.id, '→ Not Found');
        }
      }
      """

    * karate.forEach(userIds, getUser)
    And   print '✔ Batch GET complete for', userIds.length, 'user IDs'
