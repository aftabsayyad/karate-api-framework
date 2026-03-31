# ================================================================
#  Feature: Users API — Full CRUD Test Coverage
#  Target:  https://reqres.in/api/users
#  Author:  Aftab Sayyad — QA Automation Engineer
# ================================================================

@users @regression
Feature: Users API — CRUD Operations

  Background:
    # Runs before each scenario — sets base URL and auth header
    * url baseUrl
    * header Authorization = authToken
    * def usersSchema = read('classpath:schemas/user-schema.json')
    * def listSchema   = read('classpath:schemas/user-list-schema.json')


  # ────────────────────────────────────────────────────────────
  #  GET — List Users
  # ────────────────────────────────────────────────────────────

  @smoke @get
  Scenario: GET /users — Retrieve paginated user list
    Given path '/users'
    And   param page = 1
    When  method GET
    Then  status 200
    And   match response.page      == 1
    And   match response.per_page  == '#number'
    And   match response.total     == '#number'
    And   match response.data      == '#array'
    And   match response.data[0]   == '#object'
    # Schema validation
    And   match each response.data == usersSchema
    And   print '✔ GET /users — page 1 returned', response.data.length, 'users'


  @smoke @get
  Scenario: GET /users/:id — Retrieve a single user by ID
    Given path '/users/2'
    When  method GET
    Then  status 200
    And   match response.data.id         == 2
    And   match response.data.email      == '#string'
    And   match response.data.first_name == '#string'
    And   match response.data.last_name  == '#string'
    And   match response.data.avatar     == '#string'
    And   print '✔ Retrieved user:', response.data.first_name, response.data.last_name


  @get
  Scenario: GET /users — Page 2 returns different data
    Given path '/users'
    And   param page = 2
    When  method GET
    Then  status 200
    And   match response.page == 2
    And   match response.data == '#[6]'
    And   print '✔ Page 2 returned', response.data.length, 'users'


  # ────────────────────────────────────────────────────────────
  #  POST — Create User
  # ────────────────────────────────────────────────────────────

  @smoke @post @create
  Scenario: POST /users — Create a new user successfully
    * def newUser =
      """
      {
        "name":  "Aftab Sayyad",
        "job":   "QA Automation Engineer"
      }
      """
    Given path '/users'
    And   request newUser
    When  method POST
    Then  status 201
    And   match response.name      == 'Aftab Sayyad'
    And   match response.job       == 'QA Automation Engineer'
    And   match response.id        == '#string'
    And   match response.createdAt == '#string'
    And   print '✔ Created user with ID:', response.id


  @post @create
  Scenario: POST /users — Create user with minimal required fields
    * def minimalUser = { "name": "John Doe", "job": "Tester" }
    Given path '/users'
    And   request minimalUser
    When  method POST
    Then  status 201
    And   match response.name == 'John Doe'
    And   match response.id   != null
    And   print '✔ Minimal user created with ID:', response.id


  # ────────────────────────────────────────────────────────────
  #  PUT — Update User (full replacement)
  # ────────────────────────────────────────────────────────────

  @smoke @put @update
  Scenario: PUT /users/:id — Full update of a user record
    * def updatedUser =
      """
      {
        "name": "Aftab Sayyad",
        "job":  "Senior QA Automation Engineer"
      }
      """
    Given path '/users/2'
    And   request updatedUser
    When  method PUT
    Then  status 200
    And   match response.name      == 'Aftab Sayyad'
    And   match response.job       == 'Senior QA Automation Engineer'
    And   match response.updatedAt == '#string'
    And   print '✔ User updated at:', response.updatedAt


  # ────────────────────────────────────────────────────────────
  #  PATCH — Partial Update
  # ────────────────────────────────────────────────────────────

  @patch @update
  Scenario: PATCH /users/:id — Partial update — job title only
    * def patchPayload = { "job": "Lead QA Engineer" }
    Given path '/users/2'
    And   request patchPayload
    When  method PATCH
    Then  status 200
    And   match response.job       == 'Lead QA Engineer'
    And   match response.updatedAt == '#string'
    And   print '✔ PATCH successful — new job:', response.job


  # ────────────────────────────────────────────────────────────
  #  DELETE — Remove User
  # ────────────────────────────────────────────────────────────

  @smoke @delete
  Scenario: DELETE /users/:id — Delete an existing user
    Given path '/users/2'
    When  method DELETE
    Then  status 204
    And   match response == ''
    And   print '✔ DELETE /users/2 — 204 No Content confirmed'


  # ────────────────────────────────────────────────────────────
  #  CHAINED — Create then Verify (End-to-End flow)
  # ────────────────────────────────────────────────────────────

  @e2e
  Scenario: E2E — Create user then verify details are correctly stored
    # Step 1: Create user
    * def payload = { "name": "QA Engineer", "job": "Automation" }
    Given path '/users'
    And   request payload
    When  method POST
    Then  status 201
    * def createdId = response.id
    * print '✔ Step 1 — User created with ID:', createdId

    # Step 2: Update the created user
    * def updatePayload = { "name": "QA Engineer Updated", "job": "Senior Automation" }
    Given path '/users/' + createdId
    And   request updatePayload
    When  method PUT
    Then  status 200
    And   match response.name == 'QA Engineer Updated'
    And   print '✔ Step 2 — User updated:', response.updatedAt
