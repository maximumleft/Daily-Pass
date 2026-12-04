Feature: Confirmed cancellation and payment settlement

  @confirmed-stop
  Scenario: A queued debit settles after confirmed STOP and moves no money
    Given the "Content-Type" request header is "application/json"
    And the request body is:
      """
      {"subscriberId":"tel:801"}
      """
    When I request "/subscriptions" using HTTP "POST"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"state":"ACTIVE"}
      """
    Given the "Content-Type" request header is "application/json"
    And the request body is:
      """
      {"subscriberId":"tel:801","fault":"holdBeforeDebit"}
      """
    When I request "http://platform-mock:8080/demo/behavior" using HTTP "POST"
    Then the response code is "200"
    When I request "/jobs/queued-before-stop" using HTTP "POST"
    Then the response code is "202"
    When I request "/jobs/queued-before-stop?wait=1"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"state":"DONE"}
      """
    When I request "/audit?subscriberId=tel:801"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"attempts":[{"status":"UNKNOWN"}]}
      """
    When I request "http://platform-mock:8080/demo/ledger?subscriberId=tel:801"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"chargeCount":0,"requestCount":1,"codes":["RECEIVED"]}
      """
    Given the "Content-Type" request header is "application/json"
    And the request body is:
      """
      {"subscriberId":"tel:801","message":"STOP"}
      """
    When I request "http://platform-mock:8080/demo/mo" using HTTP "POST"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"statusCode":"S1000"}
      """
    When I request "/status?subscriberId=tel:801"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"state":"INACTIVE"}
      """
    When I request "http://platform-mock:8080/demo/ledger?subscriberId=tel:801"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"chargeCount":0,"subscription":"UNREGISTERED","codes":["REVOKED"]}
      """
    Given the "Content-Type" request header is "application/json"
    And the request body is:
      """
      {"subscriberId":"tel:801","fault":"none"}
      """
    When I request "http://platform-mock:8080/demo/behavior" using HTTP "POST"
    Then the response code is "200"
    When I request "http://platform-mock:8080/demo/ledger?subscriberId=tel:801&waitForDebit=1"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"requestCount":1,"chargeCount":0,"codes":["E1308"]}
      """
    When I request "/jobs/following-confirmed-stop" using HTTP "POST"
    Then the response code is "202"
    When I request "/jobs/following-confirmed-stop?wait=1"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"state":"DONE"}
      """
    When I request "http://platform-mock:8080/demo/ledger?subscriberId=tel:801"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"chargeCount":0,"requestCount":1,"smsCount":2}
      """

  @confirmed-stop
  Scenario: A delayed registration cannot reverse an explicit STOP; a fresh opt-in can
    Given the "Content-Type" request header is "application/json"
    And the request body is:
      """
      {"subscriberId":"tel:802"}
      """
    When I request "/subscriptions" using HTTP "POST"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"state":"ACTIVE"}
      """
    Given the "Content-Type" request header is "application/json"
    And the request body is:
      """
      {"subscriberId":"tel:802","message":"STOP"}
      """
    When I request "http://platform-mock:8080/demo/mo" using HTTP "POST"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"statusCode":"S1000"}
      """
    Given the "Content-Type" request header is "application/json"
    And the request body is:
      """
      {"subscriberId":"tel:802","status":"REGISTERED","timeStamp":"2099-01-02T18:00:00Z"}
      """
    When I request "http://platform-mock:8080/demo/notify" using HTTP "POST"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"statusCode":"S1000"}
      """
    When I request "/status?subscriberId=tel:802"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"state":"INACTIVE"}
      """
    When I request "/jobs/clock-ahead" using HTTP "POST"
    Then the response code is "202"
    When I request "/jobs/clock-ahead?wait=1"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"state":"DONE"}
      """
    When I request "http://platform-mock:8080/demo/ledger?subscriberId=tel:802"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"requestCount":0,"chargeCount":0,"subscription":"UNREGISTERED"}
      """
    Given the "Content-Type" request header is "application/json"
    And the request body is:
      """
      {"subscriberId":"tel:802"}
      """
    When I request "/subscriptions" using HTTP "POST"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"state":"ACTIVE"}
      """
    When I request "/status?subscriberId=tel:802"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"state":"ACTIVE"}
      """
    When I request "/jobs/explicit-reactivation" using HTTP "POST"
    Then the response code is "202"
    When I request "/jobs/explicit-reactivation?wait=1"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"state":"DONE"}
      """
    When I request "http://platform-mock:8080/demo/ledger?subscriberId=tel:802"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"chargeCount":1}
      """
    Given the "Content-Type" request header is "application/json"
    And the request body is:
      """
      {"subscriberId":"tel:802","message":"STOP"}
      """
    When I request "http://platform-mock:8080/demo/mo" using HTTP "POST"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"statusCode":"S1000"}
      """

  Scenario: Coarse operator timestamps can cancel a local opt-in even when the operator clock is behind
    Given the "Content-Type" request header is "application/json"
    And the request body is:
      """
      {"subscriberId":"tel:803"}
      """
    When I request "/subscriptions" using HTTP "POST"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"state":"ACTIVE"}
      """
    Given the "Content-Type" request header is "application/json"
    And the request body is:
      """
      {"subscriberId":"tel:803","status":"UNREGISTERED","timeStamp":"2020-05-01T10:00:00Z"}
      """
    When I request "http://platform-mock:8080/demo/notify" using HTTP "POST"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"statusCode":"S1000"}
      """
    When I request "/status?subscriberId=tel:803"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"state":"INACTIVE"}
      """
    When I request "/jobs/clock-behind" using HTTP "POST"
    Then the response code is "202"
    When I request "/jobs/clock-behind?wait=1"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"state":"DONE"}
      """
    When I request "http://platform-mock:8080/demo/ledger?subscriberId=tel:803"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"requestCount":0,"chargeCount":0}
      """

  Scenario: At overlapping precision unregistration wins, while later operator events can register again
    Given the "Content-Type" request header is "application/json"
    And the request body is:
      """
      {"subscriberId":"tel:804","status":"REGISTERED","timeStamp":"2020-05-01T10:00:00.858000Z"}
      """
    When I request "http://platform-mock:8080/demo/notify" using HTTP "POST"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"statusCode":"S1000"}
      """
    Given the "Content-Type" request header is "application/json"
    And the request body is:
      """
      {"subscriberId":"tel:804","status":"UNREGISTERED","timeStamp":"2020-05-01T10:00:00Z"}
      """
    When I request "http://platform-mock:8080/demo/notify" using HTTP "POST"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"statusCode":"S1000"}
      """
    Given the "Content-Type" request header is "application/json"
    And the request body is:
      """
      {"subscriberId":"tel:804","status":"REGISTERED","timeStamp":"2020-05-01T10:00:00.990000Z"}
      """
    When I request "http://platform-mock:8080/demo/notify" using HTTP "POST"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"statusCode":"S1000"}
      """
    When I request "/status?subscriberId=tel:804"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"state":"INACTIVE"}
      """
    When I request "/jobs/same-second" using HTTP "POST"
    Then the response code is "202"
    When I request "/jobs/same-second?wait=1"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"state":"DONE"}
      """
    When I request "http://platform-mock:8080/demo/ledger?subscriberId=tel:804"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"chargeCount":0}
      """
    Given the "Content-Type" request header is "application/json"
    And the request body is:
      """
      {"subscriberId":"tel:804","status":"REGISTERED","timeStamp":"2020-05-01T10:00:01.100000Z"}
      """
    When I request "http://platform-mock:8080/demo/notify" using HTTP "POST"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"statusCode":"S1000"}
      """
    When I request "/status?subscriberId=tel:804"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"state":"ACTIVE"}
      """
    Given the "Content-Type" request header is "application/json"
    And the request body is:
      """
      {"subscriberId":"tel:804","status":"UNREGISTERED","timeStamp":"2020-05-01T10:00:01.050000Z"}
      """
    When I request "http://platform-mock:8080/demo/notify" using HTTP "POST"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"statusCode":"S1000"}
      """
    When I request "/status?subscriberId=tel:804"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"state":"ACTIVE"}
      """
    Given the "Content-Type" request header is "application/json"
    And the request body is:
      """
      {"subscriberId":"tel:804","message":"STOP"}
      """
    When I request "http://platform-mock:8080/demo/mo" using HTTP "POST"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"statusCode":"S1000"}
      """

  @confirmed-stop
  Scenario: Retrying STOP after a rejected goodbye delivers it once and keeps billing disabled
    Given the "Content-Type" request header is "application/json"
    And the request body is:
      """
      {"subscriberId":"tel:805"}
      """
    When I request "/subscriptions" using HTTP "POST"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"state":"ACTIVE"}
      """
    Given the "Content-Type" request header is "application/json"
    And the request body is:
      """
      {"subscriberId":"tel:805","fault":"rejectSms"}
      """
    When I request "http://platform-mock:8080/demo/behavior" using HTTP "POST"
    Then the response code is "200"
    Given the "Content-Type" request header is "application/json"
    And the request body is:
      """
      {"subscriberId":"tel:805","message":"STOP"}
      """
    When I request "http://platform-mock:8080/demo/mo" using HTTP "POST"
    Then the response code is "502"
    When I request "/status?subscriberId=tel:805"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"state":"INACTIVE"}
      """
    When I request "http://platform-mock:8080/demo/ledger?subscriberId=tel:805"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"chargeCount":0,"smsCount":1,"subscription":"UNREGISTERED"}
      """
    Given the "Content-Type" request header is "application/json"
    And the request body is:
      """
      {"subscriberId":"tel:805","fault":"none"}
      """
    When I request "http://platform-mock:8080/demo/behavior" using HTTP "POST"
    Then the response code is "200"
    Given the "Content-Type" request header is "application/json"
    And the request body is:
      """
      {"subscriberId":"tel:805","message":"STOP"}
      """
    When I request "http://platform-mock:8080/demo/mo" using HTTP "POST"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"statusCode":"S1000"}
      """
    Given the "Content-Type" request header is "application/json"
    And the request body is:
      """
      {"subscriberId":"tel:805","message":"STOP"}
      """
    When I request "http://platform-mock:8080/demo/mo" using HTTP "POST"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"statusCode":"S1000"}
      """
    When I request "/jobs/after-goodbye-retry" using HTTP "POST"
    Then the response code is "202"
    When I request "/jobs/after-goodbye-retry?wait=1"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"state":"DONE"}
      """
    When I request "http://platform-mock:8080/demo/ledger?subscriberId=tel:805"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"chargeCount":0,"requestCount":0,"smsCount":2,"sms":["Welcome to Daily Pass","Goodbye from Daily Pass"]}
      """

  Scenario: An unconfirmed SMS outcome does not produce a second goodbye
    Given the "Content-Type" request header is "application/json"
    And the request body is:
      """
      {"subscriberId":"tel:806"}
      """
    When I request "/subscriptions" using HTTP "POST"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"state":"ACTIVE"}
      """
    Given the "Content-Type" request header is "application/json"
    And the request body is:
      """
      {"subscriberId":"tel:806","fault":"loseSmsReply"}
      """
    When I request "http://platform-mock:8080/demo/behavior" using HTTP "POST"
    Then the response code is "200"
    Given the "Content-Type" request header is "application/json"
    And the request body is:
      """
      {"subscriberId":"tel:806","message":"STOP"}
      """
    When I request "http://platform-mock:8080/demo/mo" using HTTP "POST"
    Then the response code is "502"
    When I request "/status?subscriberId=tel:806"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"state":"INACTIVE"}
      """
    Given the "Content-Type" request header is "application/json"
    And the request body is:
      """
      {"subscriberId":"tel:806","fault":"none"}
      """
    When I request "http://platform-mock:8080/demo/behavior" using HTTP "POST"
    Then the response code is "200"
    Given the "Content-Type" request header is "application/json"
    And the request body is:
      """
      {"subscriberId":"tel:806","message":"STOP"}
      """
    When I request "http://platform-mock:8080/demo/mo" using HTTP "POST"
    Then the response code is "502"
    When I request "http://platform-mock:8080/demo/ledger?subscriberId=tel:806"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"chargeCount":0,"smsCount":2,"sms":["Welcome to Daily Pass","Goodbye from Daily Pass"]}
      """

  @without-barrier
  Scenario: An operator without settlement guarantees cannot confirm STOP on an unresolved debit
    Given the "Content-Type" request header is "application/json"
    And the request body is:
      """
      {"subscriberId":"tel:807"}
      """
    When I request "/subscriptions" using HTTP "POST"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"state":"ACTIVE"}
      """
    Given the "Content-Type" request header is "application/json"
    And the request body is:
      """
      {"subscriberId":"tel:807","fault":"loseReply"}
      """
    When I request "http://platform-mock:8080/demo/behavior" using HTTP "POST"
    Then the response code is "200"
    When I request "/jobs/uncertain-external-debit" using HTTP "POST"
    Then the response code is "202"
    When I request "/jobs/uncertain-external-debit?wait=1"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"state":"DONE"}
      """
    When I request "/audit?subscriberId=tel:807"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"attempts":[{"status":"UNKNOWN"}]}
      """
    Given the "Content-Type" request header is "application/json"
    And the request body is:
      """
      {"subscriberId":"tel:807","message":"STOP"}
      """
    When I request "http://platform-mock:8080/demo/mo" using HTTP "POST"
    Then the response code is "502"
    When I request "/status?subscriberId=tel:807"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"state":"STOPPING"}
      """
    When I request "/jobs/external-post-stop" using HTTP "POST"
    Then the response code is "202"
    When I request "/jobs/external-post-stop?wait=1"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"state":"DONE"}
      """
    When I request "http://platform-mock:8080/demo/ledger?subscriberId=tel:807"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"chargeCount":1,"requestCount":1,"subscription":"UNREGISTERED","smsCount":1}
      """

  Scenario: A debit already received before STOP stays revoked after a new explicit opt-in
    Given the "Content-Type" request header is "application/json"
    And the request body is:
      """
      {"subscriberId":"tel:808"}
      """
    When I request "/subscriptions" using HTTP "POST"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"state":"ACTIVE"}
      """
    Given the "Content-Type" request header is "application/json"
    And the request body is:
      """
      {"subscriberId":"tel:808","fault":"holdBeforeDebit"}
      """
    When I request "http://platform-mock:8080/demo/behavior" using HTTP "POST"
    Then the response code is "200"
    When I request "/jobs/queued-before-renewal" using HTTP "POST"
    Then the response code is "202"
    When I request "/jobs/queued-before-renewal?wait=1"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"state":"DONE"}
      """
    When I request "/audit?subscriberId=tel:808"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"attempts":[{"status":"UNKNOWN"}]}
      """
    When I request "http://platform-mock:8080/demo/ledger?subscriberId=tel:808"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"chargeCount":0,"requestCount":1,"codes":["RECEIVED"]}
      """
    Given the "Content-Type" request header is "application/json"
    And the request body is:
      """
      {"subscriberId":"tel:808","message":"STOP"}
      """
    When I request "http://platform-mock:8080/demo/mo" using HTTP "POST"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"statusCode":"S1000"}
      """
    When I request "/status?subscriberId=tel:808"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"state":"INACTIVE"}
      """
    When I request "http://platform-mock:8080/demo/ledger?subscriberId=tel:808"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"chargeCount":0,"subscription":"UNREGISTERED","codes":["REVOKED"]}
      """
    Given the "Content-Type" request header is "application/json"
    And the request body is:
      """
      {"subscriberId":"tel:808"}
      """
    When I request "/subscriptions" using HTTP "POST"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"state":"ACTIVE"}
      """
    Given the "Content-Type" request header is "application/json"
    And the request body is:
      """
      {"subscriberId":"tel:808","fault":"none"}
      """
    When I request "http://platform-mock:8080/demo/behavior" using HTTP "POST"
    Then the response code is "200"
    When I request "http://platform-mock:8080/demo/ledger?subscriberId=tel:808&waitForDebit=1"
    Then the response code is "200"
    And the response body contains JSON:
      """
      {"requestCount":1,"chargeCount":0,"codes":["E1308"]}
      """
    Given the "Content-Type" request header is "application/json"
    And the request body is:
      """
      {"subscriberId":"tel:808","message":"STOP"}
      """
    When I request "http://platform-mock:8080/demo/mo" using HTTP "POST"
    Then the response code is "200"

  @next-day
  Scenario: STOP survives restart, late registration and a new billing day
    Given the "Content-Type" request header is "application/json"
    And the request body is:
      """
      {"subscriberId":"tel:801","status":"REGISTERED","timeStamp":"2099-12-01T10:00:00Z"}
      """
    When I request "http://platform-mock:8080/demo/notify" using HTTP "POST"
    Then the response code is "200"
    When I request "/jobs/next-day-after-stop" using HTTP "POST"
    Then the response code is "202"
    When I request "/jobs/next-day-after-stop?wait=1"
    Then the response body contains JSON:
      """
      {"state":"DONE"}
      """
    When I request "/status?subscriberId=tel:801"
    Then the response body contains JSON:
      """
      {"state":"INACTIVE"}
      """
    When I request "http://platform-mock:8080/demo/ledger?subscriberId=tel:801"
    Then the response body contains JSON:
      """
      {"chargeCount":0,"requestCount":1,"codes":["E1308"],"smsCount":2}
      """
