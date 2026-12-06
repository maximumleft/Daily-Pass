# language: ru
@settlement
Функциональность: Проведение вчерашнего дебета после полуночи

  @settlement-before
  Сценарий: Дебет предыдущего дня уже в обработке
    Дано в заголовке запроса "Content-Type" указано значение "application/json"
    И у клиента указано тело запроса:
      """
      {"subscriberId":"tel:8845"}
      """
    Когда клиент отправляет запрос на "/subscriptions" методом "POST"
    Тогда API возвращает HTTP-статус "200"
    Дано в заголовке запроса "Content-Type" указано значение "application/json"
    И у клиента указано тело запроса:
      """
      {"subscriberId":"tel:8845","fault":"holdBeforeDebit"}
      """
    Когда клиент отправляет запрос на "http://platform-mock:8080/demo/behavior" методом "POST"
    Тогда API возвращает HTTP-статус "200"
    Дано в заголовке запроса "Content-Type" указано значение "application/json"
    И у клиента указано тело запроса:
      """
      {}
      """
    Когда клиент отправляет запрос на "/jobs/day-one" методом "POST"
    Тогда API возвращает HTTP-статус "202"
    Когда клиент делает GET-запрос на "http://platform-mock:8080/demo/ledger?subscriberId=tel:8845&waitForDebit=1"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"codes":["RECEIVED"],"chargeCount":0}
      """

  @settlement-after
  Сценарий: Отложенный дебет проводится, затем начинается расчёт нового дня
    Дано в заголовке запроса "Content-Type" указано значение "application/json"
    И у клиента указано тело запроса:
      """
      {"subscriberId":"tel:8845","fault":"none"}
      """
    Когда клиент отправляет запрос на "http://platform-mock:8080/demo/behavior" методом "POST"
    Тогда API возвращает HTTP-статус "200"
    Когда клиент делает GET-запрос на "http://platform-mock:8080/demo/ledger?subscriberId=tel:8845&waitForDebit=1"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"codes":["S1000"],"chargeCount":1}
      """
    Когда клиент делает GET-запрос на "/jobs/day-one?wait=1"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"state":"DONE"}
      """
    Дано в заголовке запроса "Content-Type" указано значение "application/json"
    И у клиента указано тело запроса:
      """
      {}
      """
    Когда клиент отправляет запрос на "/jobs/day-two" методом "POST"
    Тогда API возвращает HTTP-статус "202"
    Когда клиент делает GET-запрос на "/jobs/day-two?wait=1"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"state":"DONE"}
      """
    Когда клиент делает GET-запрос на "http://platform-mock:8080/demo/ledger?subscriberId=tel:8845"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"requestCount":1,"requestKeys":1,"chargeCount":1,"smsCount":2,"charges":[{"amount":"5.00","at":"2030-01-02T00:00:01.000000+00:00"}]}
      """
    Когда клиент делает GET-запрос на "/audit?subscriberId=tel:8845"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"attempts":[{"day":"2030-01-01","status":"S1000","started":"2030-01-01T23:59:59.000000+00:00","settledAt":"2030-01-02T00:00:01.000000+00:00","receipt":"SENT"}]}
      """
    Дано клиент использует тело запроса из файла "/fixtures/second-key.json"
    И в заголовке запроса "Content-Type" указано значение "application/json"
    Когда клиент отправляет запрос на "http://platform-mock:8080/caas/direct/debit" методом "POST"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"statusCode":"E1318","externalTrxId":"another-settlement-key"}
      """
    Когда клиент делает GET-запрос на "http://platform-mock:8080/demo/ledger?subscriberId=tel:8845"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"requestCount":2,"requestKeys":2,"chargeCount":1,"codes":["S1000","E1318"]}
      """

  @settlement-next
  Сценарий: В следующие сутки UTC доступно одно новое списание
    Когда клиент отправляет запрос на "/jobs/settlement-next-day" методом "POST"
    Тогда API возвращает HTTP-статус "202"
    Когда клиент делает GET-запрос на "/jobs/settlement-next-day?wait=1"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"state":"DONE"}
      """
    Когда клиент отправляет запрос на "/jobs/settlement-next-day-repeat" методом "POST"
    Тогда API возвращает HTTP-статус "202"
    Когда клиент делает GET-запрос на "/jobs/settlement-next-day-repeat?wait=1"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"state":"DONE"}
      """
    Когда клиент делает GET-запрос на "http://platform-mock:8080/demo/ledger?subscriberId=tel:8845"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"chargeCount":2,"requestCount":3,"smsCount":3,"charges":[{"at":"2030-01-02T00:00:01.000000+00:00"},{"at":"2030-01-03T00:00:01.000000+00:00"}]}
      """
    Дано в заголовке запроса "Content-Type" указано значение "application/json"
    И у клиента указано тело запроса:
      """
      {"subscriberId":"tel:8845","message":"STOP"}
      """
    Когда клиент отправляет запрос на "http://platform-mock:8080/demo/mo" методом "POST"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"statusCode":"S1000"}
      """
