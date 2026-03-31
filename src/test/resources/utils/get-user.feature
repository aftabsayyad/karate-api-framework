# Reusable utility — called from data-driven scenarios
@ignore
Feature: Utility — Get User by ID

  Scenario: Get single user
    Given url baseUrl + '/users/' + userId
    When  method GET
    * def status    = responseStatus
    * def firstName = responseStatus == 200 ? response.data.first_name : 'N/A'
    * def lastName  = responseStatus == 200 ? response.data.last_name  : 'N/A'
