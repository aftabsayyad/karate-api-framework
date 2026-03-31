# Reusable utility — called from data-driven batch update
@ignore
Feature: Utility — Update User

  Scenario: Update user by ID
    Given url baseUrl + '/users/' + userId
    And   header Authorization = authToken
    And   request payload
    When  method PUT
    * def result = { id: userId, status: responseStatus, updatedAt: response.updatedAt }
