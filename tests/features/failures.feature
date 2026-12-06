# language: ru
Функциональность: Обработка отказов и неподтверждённых ответов оператора

  Сценарий: Без номера операции результат принятого оператором списания остаётся неизвестным
    Дано в заголовке запроса "Content-Type" указано значение "application/json"
    И у клиента указано тело запроса:
      """
      {"subscriberId":"tel:501"}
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
      {"subscriberId":"tel:501","fault":"omitReference"}
      """
    Когда клиент отправляет запрос на "http://platform-mock:8080/demo/behavior" методом "POST"
    Тогда API возвращает HTTP-статус "200"
    Когда клиент отправляет запрос на "/jobs/no-ref" методом "POST"
    Тогда API возвращает HTTP-статус "202"
    Когда клиент делает GET-запрос на "/jobs/no-ref?wait=1"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"state":"DONE"}
      """
    Когда клиент отправляет запрос на "/jobs/no-ref-again" методом "POST"
    Тогда API возвращает HTTP-статус "202"
    Когда клиент делает GET-запрос на "/jobs/no-ref-again?wait=1"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"state":"DONE"}
      """
    Когда клиент делает GET-запрос на "http://platform-mock:8080/demo/ledger?subscriberId=tel:501"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"requestCount":1,"chargeCount":1,"smsCount":1}
      """
    Когда клиент делает GET-запрос на "/audit?subscriberId=tel:501"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"attempts":[{"status":"UNKNOWN","referenceId":null}]}
      """
    Дано в заголовке запроса "Content-Type" указано значение "application/json"
    И у клиента указано тело запроса:
      """
      {"subscriberId":"tel:501"}
      """
    Когда клиент отправляет запрос на "http://platform-mock:8080/demo/behavior" методом "POST"
    Тогда API возвращает HTTP-статус "200"
    Дано в заголовке запроса "Content-Type" указано значение "application/json"
    И у клиента указано тело запроса:
      """
      {"subscriberId":"tel:501","message":"STOP"}
      """
    Когда клиент отправляет запрос на "http://platform-mock:8080/demo/mo" методом "POST"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"statusCode":"S1000"}
      """

  Сценарий: Ошибка доставки квитанции не приводит к повторному списанию
    Дано в заголовке запроса "Content-Type" указано значение "application/json"
    И у клиента указано тело запроса:
      """
      {"subscriberId":"tel:502"}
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
      {"subscriberId":"tel:502","fault":"rejectSms"}
      """
    Когда клиент отправляет запрос на "http://platform-mock:8080/demo/behavior" методом "POST"
    Тогда API возвращает HTTP-статус "200"
    Когда клиент отправляет запрос на "/jobs/receipt-failure" методом "POST"
    Тогда API возвращает HTTP-статус "202"
    Когда клиент делает GET-запрос на "/jobs/receipt-failure?wait=1"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"state":"DONE"}
      """
    Когда клиент отправляет запрос на "/jobs/receipt-failure-repeat" методом "POST"
    Тогда API возвращает HTTP-статус "202"
    Когда клиент делает GET-запрос на "/jobs/receipt-failure-repeat?wait=1"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"state":"DONE"}
      """
    Когда клиент делает GET-запрос на "http://platform-mock:8080/demo/ledger?subscriberId=tel:502"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"requestCount":1,"chargeCount":1,"smsCount":1}
      """
    Когда клиент делает GET-запрос на "/audit?subscriberId=tel:502"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"attempts":[{"status":"S1000","receipt":"UNCONFIRMED"}]}
      """
    Дано в заголовке запроса "Content-Type" указано значение "application/json"
    И у клиента указано тело запроса:
      """
      {"subscriberId":"tel:502"}
      """
    Когда клиент отправляет запрос на "http://platform-mock:8080/demo/behavior" методом "POST"
    Тогда API возвращает HTTP-статус "200"
    Дано в заголовке запроса "Content-Type" указано значение "application/json"
    И у клиента указано тело запроса:
      """
      {"subscriberId":"tel:502","message":"STOP"}
      """
    Когда клиент отправляет запрос на "http://platform-mock:8080/demo/mo" методом "POST"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"statusCode":"S1000"}
      """

  Сценарий: При отказе оператора обработать STOP списания блокируются до завершения отписки
    Дано в заголовке запроса "Content-Type" указано значение "application/json"
    И у клиента указано тело запроса:
      """
      {"subscriberId":"tel:503"}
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
      {"subscriberId":"tel:503","fault":"rejectSubscription"}
      """
    Когда клиент отправляет запрос на "http://platform-mock:8080/demo/behavior" методом "POST"
    Тогда API возвращает HTTP-статус "200"
    Дано в заголовке запроса "Content-Type" указано значение "application/json"
    И у клиента указано тело запроса:
      """
      {"subscriberId":"tel:503","message":"STOP"}
      """
    Когда клиент отправляет запрос на "http://platform-mock:8080/demo/mo" методом "POST"
    Тогда API возвращает HTTP-статус "502"
    Когда клиент делает GET-запрос на "/status?subscriberId=tel:503"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"state":"STOPPING"}
      """
    Когда клиент отправляет запрос на "/jobs/stopping" методом "POST"
    Тогда API возвращает HTTP-статус "202"
    Когда клиент делает GET-запрос на "/jobs/stopping?wait=1"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"state":"DONE"}
      """
    Когда клиент делает GET-запрос на "http://platform-mock:8080/demo/ledger?subscriberId=tel:503"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"requestCount":0,"chargeCount":0}
      """
    Дано в заголовке запроса "Content-Type" указано значение "application/json"
    И у клиента указано тело запроса:
      """
      {"subscriberId":"tel:503"}
      """
    Когда клиент отправляет запрос на "http://platform-mock:8080/demo/behavior" методом "POST"
    Тогда API возвращает HTTP-статус "200"
    Дано в заголовке запроса "Content-Type" указано значение "application/json"
    И у клиента указано тело запроса:
      """
      {"subscriberId":"tel:503","message":"STOP"}
      """
    Когда клиент отправляет запрос на "http://platform-mock:8080/demo/mo" методом "POST"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"statusCode":"S1000"}
      """
    Когда клиент делает GET-запрос на "/status?subscriberId=tel:503"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"state":"INACTIVE"}
      """

  Сценарий: При недостатке средств параллельная задача дожидается назначенного времени повтора
    Дано в заголовке запроса "Content-Type" указано значение "application/json"
    И у клиента указано тело запроса:
      """
      {"subscriberId":"tel:504"}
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
      {"subscriberId":"tel:504","codes":["E1326","S1000"]}
      """
    Когда клиент отправляет запрос на "http://platform-mock:8080/demo/behavior" методом "POST"
    Тогда API возвращает HTTP-статус "200"
    Когда клиент отправляет запрос на "/jobs/backoff-first" методом "POST"
    Тогда API возвращает HTTP-статус "202"
    Когда клиент делает GET-запрос на "http://platform-mock:8080/demo/ledger?subscriberId=tel:504&waitForDebit=1"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"requestCount":1}
      """
    Когда клиент отправляет запрос на "/jobs/backoff-second" методом "POST"
    Тогда API возвращает HTTP-статус "202"
    Когда клиент делает GET-запрос на "/jobs/backoff-second?wait=1"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"state":"DONE"}
      """
    Когда клиент делает GET-запрос на "/jobs/backoff-first?wait=1"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"state":"DONE"}
      """
    Когда клиент делает GET-запрос на "/audit?subscriberId=tel:504"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"attempts":[{"status":"E1326","sequence":1},{"status":"S1000","sequence":2}]}
      """
    Когда клиент делает GET-запрос на "http://platform-mock:8080/demo/ledger?subscriberId=tel:504"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"requestCount":2,"requestKeys":1,"chargeCount":1}
      """
    Дано в заголовке запроса "Content-Type" указано значение "application/json"
    И у клиента указано тело запроса:
      """
      {"subscriberId":"tel:504","message":"STOP"}
      """
    Когда клиент отправляет запрос на "http://platform-mock:8080/demo/mo" методом "POST"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"statusCode":"S1000"}
      """

  Сценарий: Повтор запроса с ключом успешной операции не вызывает второго списания у оператора
    Дано клиент использует тело запроса из файла "/fixtures/debit.json"
    И в заголовке запроса "Content-Type" указано значение "application/json"
    Когда клиент отправляет запрос на "http://platform-mock:8080/caas/direct/debit" методом "POST"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"statusCode":"S1000","externalTrxId":"demo-replay"}
      """
    Дано клиент использует тело запроса из файла "/fixtures/debit.json"
    И в заголовке запроса "Content-Type" указано значение "application/json"
    Когда клиент отправляет запрос на "http://platform-mock:8080/caas/direct/debit" методом "POST"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"statusCode":"E1337","externalTrxId":"demo-replay"}
      """
    Когда клиент делает GET-запрос на "http://platform-mock:8080/demo/ledger?subscriberId=alias-replay"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"chargeCount":1,"requestCount":2,"requestKeys":1,"codes":["S1000","E1337"]}
      """

  Сценарий: Оператор отклоняет сумму с более чем двумя знаками после запятой
    Дано клиент использует тело запроса из файла "/fixtures/amount.json"
    И в заголовке запроса "Content-Type" указано значение "application/json"
    Когда клиент отправляет запрос на "http://platform-mock:8080/caas/direct/debit" методом "POST"
    Тогда API возвращает HTTP-статус "400"
    Когда клиент делает GET-запрос на "http://platform-mock:8080/demo/ledger?subscriberId=alias-invalid"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"requestCount":0,"chargeCount":0}
      """

  @storage-outage
  Сценарий: При недоступности базы абонентов сервис возвращает ошибку хранилища
    Когда клиент делает GET-запрос на "/status?subscriberId=tel:401"
    Тогда API возвращает HTTP-статус "503"
    И ответ содержит JSON:
      """
      {"error":"Storage unavailable"}
      """
