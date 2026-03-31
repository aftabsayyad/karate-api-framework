# ================================================================
#  Feature: Posts API — Full CRUD via JSONPlaceholder
#  Target:  https://jsonplaceholder.typicode.com/posts
#  Author:  Aftab Sayyad — QA Automation Engineer
# ================================================================

@posts @regression
Feature: Posts API — CRUD Operations (JSONPlaceholder)

  Background:
    * url jpUrl
    * def postSchema = read('classpath:schemas/post-schema.json')


  # ────────────────────────────────────────────────────────────
  #  GET
  # ────────────────────────────────────────────────────────────

  @smoke @get
  Scenario: GET /posts — Retrieve all posts
    Given path '/posts'
    When  method GET
    Then  status 200
    And   match response == '#array'
    And   match response.length == 100
    And   match each response   == postSchema
    And   print '✔ GET /posts — 100 posts returned and schema validated'


  @smoke @get
  Scenario: GET /posts/:id — Get a single post
    Given path '/posts/1'
    When  method GET
    Then  status 200
    And   match response.id     == 1
    And   match response.userId == '#number'
    And   match response.title  == '#string'
    And   match response.body   == '#string'
    And   print '✔ GET /posts/1 — title:', response.title


  @get
  Scenario: GET /posts — Filter by userId query param
    Given path '/posts'
    And   param userId = 1
    When  method GET
    Then  status 200
    And   match response == '#array'
    And   match each response.userId == 1
    And   print '✔ Filtered posts for userId=1:', response.length, 'posts found'


  @get
  Scenario: GET /posts/:id/comments — Get comments for a post
    Given path '/posts/1/comments'
    When  method GET
    Then  status 200
    And   match response        == '#array'
    And   match each response.postId == 1
    And   match each response.email  == '#string'
    And   print '✔ Post 1 has', response.length, 'comments'


  # ────────────────────────────────────────────────────────────
  #  POST — Create
  # ────────────────────────────────────────────────────────────

  @smoke @post
  Scenario: POST /posts — Create a new post
    * def newPost =
      """
      {
        "title":  "API Testing Best Practices",
        "body":   "Karate DSL enables powerful API automation with minimal setup.",
        "userId": 1
      }
      """
    Given path '/posts'
    And   request newPost
    When  method POST
    Then  status 201
    And   match response.title  == 'API Testing Best Practices'
    And   match response.userId == 1
    And   match response.id     == '#number'
    And   print '✔ Post created with ID:', response.id


  # ────────────────────────────────────────────────────────────
  #  PUT — Full Update
  # ────────────────────────────────────────────────────────────

  @put @update
  Scenario: PUT /posts/:id — Full replacement update
    * def updatedPost =
      """
      {
        "id":     1,
        "title":  "Updated: API Automation with Karate",
        "body":   "Karate combines API testing and BDD in one framework.",
        "userId": 1
      }
      """
    Given path '/posts/1'
    And   request updatedPost
    When  method PUT
    Then  status 200
    And   match response.id    == 1
    And   match response.title == 'Updated: API Automation with Karate'
    And   print '✔ PUT /posts/1 — successfully updated'


  # ────────────────────────────────────────────────────────────
  #  PATCH — Partial Update
  # ────────────────────────────────────────────────────────────

  @patch @update
  Scenario: PATCH /posts/:id — Update title only
    * def patch = { "title": "Patched Title — QA Automation" }
    Given path '/posts/1'
    And   request patch
    When  method PATCH
    Then  status 200
    And   match response.title == 'Patched Title — QA Automation'
    And   print '✔ PATCH successful — new title:', response.title


  # ────────────────────────────────────────────────────────────
  #  DELETE
  # ────────────────────────────────────────────────────────────

  @delete
  Scenario: DELETE /posts/:id — Delete a post
    Given path '/posts/1'
    When  method DELETE
    Then  status 200
    And   match response == {}
    And   print '✔ DELETE /posts/1 — confirmed'


  # ────────────────────────────────────────────────────────────
  #  NEGATIVE
  # ────────────────────────────────────────────────────────────

  @negative @404
  Scenario: GET /posts/:id — Non-existent post returns 404
    Given path '/posts/99999'
    When  method GET
    Then  status 404
    And   print '✔ 404 confirmed for non-existent post'
