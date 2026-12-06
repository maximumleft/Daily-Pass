# language: ru
Функциональность: Одновременное списание, отписка и перезапуск

  Сценарий: Второй абонент успевает отписаться после отбора подписок и до своей очереди на списание
    Дано в заголовке запроса "Content-Type" указано значение "application/json"
    И у клиента указано тело запроса:
      """
      {"subscriberId":"tel:310"}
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
      {"subscriberId":"tel:311"}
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
      {"subscriberId":"tel:310","hold":true}
      """
    Когда клиент отправляет запрос на "http://platform-mock:8080/demo/behavior" методом "POST"
    Тогда API возвращает HTTP-статус "200"
    Когда клиент отправляет запрос на "/jobs/overlap" методом "POST"
    Тогда API возвращает HTTP-статус "202"
    Когда клиент делает GET-запрос на "http://platform-mock:8080/demo/ledger?subscriberId=tel:310&waitForDebit=1"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"requestCount":1}
      """
    Дано в заголовке запроса "Content-Type" указано значение "application/json"
    И у клиента указано тело запроса:
      """
      {"subscriberId":"tel:311","message":"STOP"}
      """
    Когда клиент отправляет запрос на "http://platform-mock:8080/demo/mo" методом "POST"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"statusCode":"S1000"}
      """
    Когда клиент делает GET-запрос на "/status?subscriberId=tel:311"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"state":"INACTIVE"}
      """
    Когда клиент отправляет запрос на "/jobs/overlap-second" методом "POST"
    Тогда API возвращает HTTP-статус "202"
    Дано в заголовке запроса "Content-Type" указано значение "application/json"
    И у клиента указано тело запроса:
      """
      {"subscriberId":"tel:310","hold":false}
      """
    Когда клиент отправляет запрос на "http://platform-mock:8080/demo/behavior" методом "POST"
    Тогда API возвращает HTTP-статус "200"
    Когда клиент делает GET-запрос на "/jobs/overlap?wait=1"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"state":"DONE"}
      """
    Когда клиент делает GET-запрос на "/jobs/overlap-second?wait=1"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"state":"DONE"}
      """
    Когда клиент делает GET-запрос на "http://platform-mock:8080/demo/ledger?subscriberId=tel:311"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"chargeCount":0,"requestCount":0,"smsCount":2}
      """
    Когда клиент делает GET-запрос на "http://platform-mock:8080/demo/ledger?subscriberId=tel:310"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"chargeCount":1,"requestCount":1,"smsCount":2}
      """
    Дано в заголовке запроса "Content-Type" указано значение "application/json"
    И у клиента указано тело запроса:
      """
      {"subscriberId":"tel:310","message":"STOP"}
      """
    Когда клиент отправляет запрос на "http://platform-mock:8080/demo/mo" методом "POST"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"statusCode":"S1000"}
      """

  @before-restart
  Сценарий: Оператор проводит платёж, пока задача ожидает ответ
    Дано в заголовке запроса "Content-Type" указано значение "application/json"
    И у клиента указано тело запроса:
      """
      {"subscriberId":"tel:402"}
      """
    Когда клиент отправляет запрос на "/subscriptions" методом "POST"
    Тогда API возвращает HTTP-статус "200"
    Когда клиент отправляет запрос на "/jobs/day-one" методом "POST"
    Тогда API возвращает HTTP-статус "202"
    Когда клиент делает GET-запрос на "/jobs/day-one?wait=1"
    Тогда ответ содержит JSON:
      """
      {"state":"DONE"}
      """
    Дано в заголовке запроса "Content-Type" указано значение "application/json"
    И у клиента указано тело запроса:
      """
      {"subscriberId":"tel:401"}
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
      {"subscriberId":"tel:401","hold":true}
      """
    Когда клиент отправляет запрос на "http://platform-mock:8080/demo/behavior" методом "POST"
    Тогда API возвращает HTTP-статус "200"
    Когда клиент отправляет запрос на "/jobs/in-flight" методом "POST"
    Тогда API возвращает HTTP-статус "202"
    Когда клиент делает GET-запрос на "http://platform-mock:8080/demo/ledger?subscriberId=tel:401&waitForDebit=1"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"requestCount":1,"chargeCount":1,"smsCount":1}
      """
    Когда клиент делает GET-запрос на "/audit?subscriberId=tel:401"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"attempts":[{"status":"PENDING"}]}
      """

  @after-restart
  Сценарий: После перезапуска обоих контейнеров прерванная попытка остаётся в журнале
    Когда клиент делает GET-запрос на "/jobs/in-flight"
    Тогда ответ содержит JSON:
      """
      {"state":"INTERRUPTED"}
      """
    Дано в заголовке запроса "Content-Type" указано значение "application/json"
    И у клиента указано тело запроса:
      """
      {"subscriberId":"tel:401","hold":false}
      """
    Когда клиент отправляет запрос на "http://platform-mock:8080/demo/behavior" методом "POST"
    Тогда API возвращает HTTP-статус "200"
    Когда клиент отправляет запрос на "/jobs/after-restart" методом "POST"
    Тогда API возвращает HTTP-статус "202"
    Когда клиент делает GET-запрос на "/jobs/after-restart?wait=1"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"state":"DONE"}
      """
    Когда клиент делает GET-запрос на "/status?subscriberId=tel:401"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"state":"ACTIVE"}
      """
    Когда клиент делает GET-запрос на "/audit?subscriberId=tel:401"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"attempts":[{"status":"UNKNOWN","sequence":1,"referenceId":null}]}
      """
    Когда клиент делает GET-запрос на "http://platform-mock:8080/demo/ledger?subscriberId=tel:401"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"requestCount":1,"chargeCount":1,"smsCount":1}
      """
