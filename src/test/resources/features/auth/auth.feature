# ================================================================
#  Feature: Authentication Flow — Login, Token & Protected Access
#  Target:  https://reqres.in/api
#  Author:  Aftab Sayyad — QA Automation Engineer
# ================================================================

@auth @regression
Feature: Authentication — Token-Based API Auth Flow

  Background:
    * url baseUrl


  # ────────────────────────────────────────────────────────────
  #  LOGIN — Acquire Token
  # ────────────────────────────────────────────────────────────

  @smoke @login
  Scenario: POST /login — Valid credentials return a token
    * def loginPayload =
      """
      {
        "email":    "eve.holt@reqres.in",
        "password": "cityslicka"
      }
      """
    Given path '/login'
    And   request loginPayload
    When  method POST
    Then  status 200
    And   match response.token == '#string'
    And   match response.token.length > 5
    * def acquiredToken = response.token
    And   print '✔ Token acquired:', acquiredToken


  # ────────────────────────────────────────────────────────────
  #  TOKEN FLOW — Login then use token for subsequent request
  # ────────────────────────────────────────────────────────────

  @smoke @e2e @token-flow
  Scenario: E2E — Login, extract token, use token for authenticated GET
    # Step 1 — Login and capture token
    Given path '/login'
    And   request { "email": "eve.holt@reqres.in", "password": "cityslicka" }
    When  method POST
    Then  status 200
    * def liveToken = 'Bearer ' + response.token
    * print '✔ Step 1 — Logged in, token:', liveToken

    # Step 2 — Use token to call protected resource
    Given path '/users/2'
    And   header Authorization = liveToken
    When  method GET
    Then  status 200
    And   match response.data.id == 2
    And   print '✔ Step 2 — Authenticated request succeeded, user:', response.data.email


  # ────────────────────────────────────────────────────────────
  #  REGISTER — New User Registration
  # ────────────────────────────────────────────────────────────

  @register @smoke
  Scenario: POST /register — Successful registration returns token + id
    * def registerPayload =
      """
      {
        "email":    "eve.holt@reqres.in",
        "password": "pistol"
      }
      """
    Given path '/register'
    And   request registerPayload
    When  method POST
    Then  status 200
    And   match response.id    == '#number'
    And   match response.token == '#string'
    And   print '✔ Registration successful — ID:', response.id, '| Token:', response.token


  # ────────────────────────────────────────────────────────────
  #  NEGATIVE — Auth Failures
  # ────────────────────────────────────────────────────────────

  @negative @auth
  Scenario: POST /login — Empty body returns 400
    Given path '/login'
    And   request {}
    When  method POST
    Then  status 400
    And   match response.error == '#string'
    And   print '✔ 400 confirmed — empty login body rejected:', response.error


  @negative @auth
  Scenario: POST /login — Missing email field returns 400
    Given path '/login'
    And   request { "password": "somepassword" }
    When  method POST
    Then  status 400
    And   match response.error == 'Missing email or username'
    And   print '✔ 400 confirmed — missing email error correct'


  @negative @auth
  Scenario: POST /login — Missing password field returns 400
    Given path '/login'
    And   request { "email": "eve.holt@reqres.in" }
    When  method POST
    Then  status 400
    And   match response.error == 'Missing password'
    And   print '✔ 400 confirmed — missing password error correct'


  @negative @auth
  Scenario: POST /register — Unrecognised email returns 400
    Given path '/register'
    And   request { "email": "random@unknown.com", "password": "pass123" }
    When  method POST
    Then  status 400
    And   match response.error == 'Note: Only defined users succeed registration'
    And   print '✔ 400 confirmed — unrecognised email correctly rejected'
