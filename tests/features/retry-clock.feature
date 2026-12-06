# language: ru
@retry-clock
Функциональность: Интервалы повторов и сверка платежа с журналом оператора

  @retry-first
  Сценарий: После первого отказа повтор назначен через секунду
    Дано в заголовке запроса "Content-Type" указано значение "application/json"
    И у клиента указано тело запроса:
      """
      {"subscriberId":"tel:8800"}
      """
    Когда клиент отправляет запрос на "/subscriptions" методом "POST"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"state":"ACTIVE"}
      """
    Дано в заголовке запроса "Content-Type" указано значение "application/json"
    И у клиента указано тело запроса:
      """
      {"subscriberId":"tel:8800","codes":["E1326","E1318","S1000"]}
      """
    Когда клиент отправляет запрос на "http://platform-mock:8080/demo/behavior" методом "POST"
    Тогда API возвращает HTTP-статус "200"
    Когда клиент отправляет запрос на "/jobs/retry-clock" методом "POST"
    Тогда API возвращает HTTP-статус "202"
    Когда клиент делает GET-запрос на "/jobs/retry-clock?wait=1"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"state":"RUNNING"}
      """
    Когда клиент делает GET-запрос на "http://platform-mock:8080/demo/ledger?subscriberId=tel:8800"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"requestCount":1,"codes":["E1326"],"chargeCount":0}
      """
    Когда клиент делает GET-запрос на "/audit?subscriberId=tel:8800"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {
        "attempts": [
          {"sequence": 1, "status": "E1326", "started": "2030-01-01T00:00:00.000000+00:00", "retryAt": 1893456001, "referenceId": null}
        ]
      }
      """

  @retry-second
  Сценарий: Через секунду происходит вторая попытка, следующий повтор назначен ещё через две
    Когда клиент делает GET-запрос на "/jobs/retry-clock?wait=1"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"state":"RUNNING"}
      """
    Когда клиент делает GET-запрос на "http://platform-mock:8080/demo/ledger?subscriberId=tel:8800"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"requestCount":2,"codes":["E1326","E1318"],"chargeCount":0}
      """
    Когда клиент делает GET-запрос на "/audit?subscriberId=tel:8800"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {
        "attempts": [
          {"sequence": 1, "status": "E1326", "started": "2030-01-01T00:00:00.000000+00:00", "retryAt": 1893456001, "referenceId": null},
          {"sequence": 2, "status": "E1318", "started": "2030-01-01T00:00:01.000000+00:00", "retryAt": 1893456003, "referenceId": null}
        ]
      }
      """

  @retry-early
  Сценарий: За секунду до третьей попытки деньги ещё не списаны
    Когда клиент делает GET-запрос на "/jobs/retry-clock?wait=1"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"state":"RUNNING"}
      """
    Когда клиент делает GET-запрос на "http://platform-mock:8080/demo/ledger?subscriberId=tel:8800"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"requestCount":2,"requestKeys":1,"chargeCount":0}
      """

  @retry-paid
  Сценарий: Через три секунды номер проведённого платежа совпадает в журнале, аудите и SMS
    Когда клиент делает GET-запрос на "/jobs/retry-clock?wait=1"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"state":"DONE"}
      """
    Когда клиент делает GET-запрос на "http://platform-mock:8080/demo/ledger?subscriberId=tel:8800"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {
        "chargeCount": 1,
        "requestCount": 3,
        "requestKeys": 1,
        "codes": ["E1326", "E1318", "S1000"],
        "charges": [{"referenceId": "00000000000000000000000000000003", "amount": "5.00"}],
        "sms": ["Daily Pass: 5.00 XTS. Reference 00000000000000000000000000000003"]
      }
      """
    Когда клиент делает GET-запрос на "/audit?subscriberId=tel:8800"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {
        "attempts": [
          {"sequence": 1, "status": "E1326", "started": "2030-01-01T00:00:00.000000+00:00", "retryAt": 1893456001, "referenceId": null},
          {"sequence": 2, "status": "E1318", "started": "2030-01-01T00:00:01.000000+00:00", "retryAt": 1893456003, "referenceId": null},
          {"sequence": 3, "status": "S1000", "started": "2030-01-01T00:00:03.000000+00:00", "retryAt": null, "referenceId": "00000000000000000000000000000003", "receipt": "SENT"}
        ]
      }
      """
    Дано в заголовке запроса "Content-Type" указано значение "application/json"
    И у клиента указано тело запроса:
      """
      {"subscriberId":"tel:8800","message":"STOP"}
      """
    Когда клиент отправляет запрос на "http://platform-mock:8080/demo/mo" методом "POST"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"statusCode":"S1000"}
      """
