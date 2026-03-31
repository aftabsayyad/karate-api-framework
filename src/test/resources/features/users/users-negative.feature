# ================================================================
#  Feature: Users API — Negative Tests & Edge Cases
#  Target:  https://reqres.in/api/users
#  Author:  Aftab Sayyad — QA Automation Engineer
# ================================================================

@users @negative @regression
Feature: Users API — Negative Scenarios & Edge Cases

  Background:
    * url baseUrl
    * header Authorization = authToken


  # ────────────────────────────────────────────────────────────
  #  404 — Resource Not Found
  # ────────────────────────────────────────────────────────────

  @negative @404
  Scenario: GET /users/:id — Non-existent user returns 404
    Given path '/users/9999'
    When  method GET
    Then  status 404
    And   match response == {}
    And   print '✔ 404 confirmed for non-existent user ID: 9999'


  @negative @404
  Scenario: GET /unknown/:id — Non-existent resource returns 404
    Given path '/unknown/9999'
    When  method GET
    Then  status 404
    And   match response == {}
    And   print '✔ 404 confirmed for unknown resource'


  # ────────────────────────────────────────────────────────────
  #  POST — Validation Failures
  # ────────────────────────────────────────────────────────────

  @negative @post
  Scenario: POST /users — Empty payload still returns 201 (API is lenient)
    Given path '/users'
    And   request {}
    When  method POST
    Then  status 201
    And   match response.id        == '#string'
    And   match response.createdAt == '#string'
    And   print '✔ Empty payload handled gracefully — ID:', response.id


  @negative @post
  Scenario: POST /users — Payload with null values
    * def payload = { "name": null, "job": null }
    Given path '/users'
    And   request payload
    When  method POST
    Then  status 201
    And   print '✔ Null values handled — ReqRes accepts permissively'


  # ────────────────────────────────────────────────────────────
  #  AUTH — Login & Register
  # ────────────────────────────────────────────────────────────

  @auth @smoke
  Scenario: POST /login — Successful login returns token
    * def loginPayload = { "email": "eve.holt@reqres.in", "password": "cityslicka" }
    Given path '/login'
    And   request loginPayload
    When  method POST
    Then  status 200
    And   match response.token == '#string'
    And   print '✔ Login successful — Token:', response.token


  @auth @negative
  Scenario: POST /login — Missing password returns 400
    * def badLogin = { "email": "peter@klaven.com" }
    Given path '/login'
    And   request badLogin
    When  method POST
    Then  status 400
    And   match response.error == 'Missing password'
    And   print '✔ 400 confirmed — Missing password error returned'


  @auth @negative
  Scenario: POST /login — Wrong credentials returns 400
    * def badCreds = { "email": "invalid@test.com", "password": "wrongpass" }
    Given path '/login'
    And   request badCreds
    When  method POST
    Then  status 400
    And   match response.error == '#string'
    And   print '✔ 400 confirmed — Invalid credentials rejected'


  @auth @negative
  Scenario: POST /register — Missing password returns 400
    * def badRegister = { "email": "sydney@fife.com" }
    Given path '/register'
    And   request badRegister
    When  method POST
    Then  status 400
    And   match response.error == 'Missing password'
    And   print '✔ 400 confirmed — Register without password rejected'


  # ────────────────────────────────────────────────────────────
  #  EDGE CASES — Boundary & Special Inputs
  # ────────────────────────────────────────────────────────────

  @edge
  Scenario: GET /users — Very large page number returns empty data
    Given path '/users'
    And   param page = 99999
    When  method GET
    Then  status 200
    And   match response.data == '##[]'
    And   print '✔ Edge case — page 99999 returns', response.data.length, 'users'


  @edge
  Scenario: GET /users — page=0 treated as first page
    Given path '/users'
    And   param page = 0
    When  method GET
    Then  status 200
    And   print '✔ Edge case — page=0 handled, returned', response.data.length, 'users'


  @edge
  Scenario: POST /users — Extremely long name field
    * def longName = 'A'.repeat(1000)
    * def payload  = { "name": "#(longName)", "job": "QA Engineer" }
    Given path '/users'
    And   request payload
    When  method POST
    Then  status 201
    And   print '✔ Edge case — long name accepted, ID:', response.id


  @edge
  Scenario: POST /users — Special characters in payload
    * def specialPayload =
      """
      {
        "name": "Test <User> & 'Special' \"Chars\"",
        "job":  "QA & Automation | Engineer"
      }
      """
    Given path '/users'
    And   request specialPayload
    When  method POST
    Then  status 201
    And   print '✔ Edge case — special characters accepted'


  @edge
  Scenario: DELETE /users — Delete non-existent user still returns 204
    Given path '/users/999999'
    When  method DELETE
    Then  status 204
    And   print '✔ Edge case — DELETE on non-existent ID returns 204 (idempotent)'
