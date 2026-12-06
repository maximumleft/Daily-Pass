# language: ru
Функциональность: Подтверждённая отписка и проведение платежей

  @confirmed-stop
  Сценарий: После подтверждённого STOP оператор завершает ожидающий запрос без списания
    Дано в заголовке запроса "Content-Type" указано значение "application/json"
    И у клиента указано тело запроса:
      """
      {"subscriberId":"tel:801"}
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
      {"subscriberId":"tel:801","fault":"holdBeforeDebit"}
      """
    Когда клиент отправляет запрос на "http://platform-mock:8080/demo/behavior" методом "POST"
    Тогда API возвращает HTTP-статус "200"
    Когда клиент отправляет запрос на "/jobs/queued-before-stop" методом "POST"
    Тогда API возвращает HTTP-статус "202"
    Когда клиент делает GET-запрос на "/jobs/queued-before-stop?wait=1"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"state":"DONE"}
      """
    Когда клиент делает GET-запрос на "/audit?subscriberId=tel:801"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"attempts":[{"status":"UNKNOWN"}]}
      """
    Когда клиент делает GET-запрос на "http://platform-mock:8080/demo/ledger?subscriberId=tel:801"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"chargeCount":0,"requestCount":1,"codes":["RECEIVED"]}
      """
    Дано в заголовке запроса "Content-Type" указано значение "application/json"
    И у клиента указано тело запроса:
      """
      {"subscriberId":"tel:801","message":"STOP"}
      """
    Когда клиент отправляет запрос на "http://platform-mock:8080/demo/mo" методом "POST"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"statusCode":"S1000"}
      """
    Когда клиент делает GET-запрос на "/status?subscriberId=tel:801"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"state":"INACTIVE"}
      """
    Когда клиент делает GET-запрос на "http://platform-mock:8080/demo/ledger?subscriberId=tel:801"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"chargeCount":0,"subscription":"UNREGISTERED","codes":["REVOKED"]}
      """
    Дано в заголовке запроса "Content-Type" указано значение "application/json"
    И у клиента указано тело запроса:
      """
      {"subscriberId":"tel:801","fault":"none"}
      """
    Когда клиент отправляет запрос на "http://platform-mock:8080/demo/behavior" методом "POST"
    Тогда API возвращает HTTP-статус "200"
    Когда клиент делает GET-запрос на "http://platform-mock:8080/demo/ledger?subscriberId=tel:801&waitForDebit=1"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"requestCount":1,"chargeCount":0,"codes":["E1308"]}
      """
    Когда клиент отправляет запрос на "/jobs/following-confirmed-stop" методом "POST"
    Тогда API возвращает HTTP-статус "202"
    Когда клиент делает GET-запрос на "/jobs/following-confirmed-stop?wait=1"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"state":"DONE"}
      """
    Когда клиент делает GET-запрос на "http://platform-mock:8080/demo/ledger?subscriberId=tel:801"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"chargeCount":0,"requestCount":1,"smsCount":2}
      """

  @confirmed-stop
  Сценарий: Запоздавшее уведомление о регистрации не отменяет STOP, а повторное явное подключение восстанавливает подписку
    Дано в заголовке запроса "Content-Type" указано значение "application/json"
    И у клиента указано тело запроса:
      """
      {"subscriberId":"tel:802"}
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
      {"subscriberId":"tel:802","message":"STOP"}
      """
    Когда клиент отправляет запрос на "http://platform-mock:8080/demo/mo" методом "POST"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"statusCode":"S1000"}
      """
    Дано в заголовке запроса "Content-Type" указано значение "application/json"
    И у клиента указано тело запроса:
      """
      {"subscriberId":"tel:802","status":"REGISTERED","timeStamp":"2099-01-02T18:00:00Z"}
      """
    Когда клиент отправляет запрос на "http://platform-mock:8080/demo/notify" методом "POST"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"statusCode":"S1000"}
      """
    Когда клиент делает GET-запрос на "/status?subscriberId=tel:802"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"state":"INACTIVE"}
      """
    Когда клиент отправляет запрос на "/jobs/clock-ahead" методом "POST"
    Тогда API возвращает HTTP-статус "202"
    Когда клиент делает GET-запрос на "/jobs/clock-ahead?wait=1"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"state":"DONE"}
      """
    Когда клиент делает GET-запрос на "http://platform-mock:8080/demo/ledger?subscriberId=tel:802"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"requestCount":0,"chargeCount":0,"subscription":"UNREGISTERED"}
      """
    Дано в заголовке запроса "Content-Type" указано значение "application/json"
    И у клиента указано тело запроса:
      """
      {"subscriberId":"tel:802"}
      """
    Когда клиент отправляет запрос на "/subscriptions" методом "POST"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"state":"ACTIVE"}
      """
    Когда клиент делает GET-запрос на "/status?subscriberId=tel:802"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"state":"ACTIVE"}
      """
    Когда клиент отправляет запрос на "/jobs/explicit-reactivation" методом "POST"
    Тогда API возвращает HTTP-статус "202"
    Когда клиент делает GET-запрос на "/jobs/explicit-reactivation?wait=1"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"state":"DONE"}
      """
    Когда клиент делает GET-запрос на "http://platform-mock:8080/demo/ledger?subscriberId=tel:802"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"chargeCount":1}
      """
    Дано в заголовке запроса "Content-Type" указано значение "application/json"
    И у клиента указано тело запроса:
      """
      {"subscriberId":"tel:802","message":"STOP"}
      """
    Когда клиент отправляет запрос на "http://platform-mock:8080/demo/mo" методом "POST"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"statusCode":"S1000"}
      """

  Сценарий: Уведомление с точностью до секунды отменяет подписку даже при отставании часов оператора
    Дано в заголовке запроса "Content-Type" указано значение "application/json"
    И у клиента указано тело запроса:
      """
      {"subscriberId":"tel:803"}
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
      {"subscriberId":"tel:803","status":"UNREGISTERED","timeStamp":"2020-05-01T10:00:00Z"}
      """
    Когда клиент отправляет запрос на "http://platform-mock:8080/demo/notify" методом "POST"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"statusCode":"S1000"}
      """
    Когда клиент делает GET-запрос на "/status?subscriberId=tel:803"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"state":"INACTIVE"}
      """
    Когда клиент отправляет запрос на "/jobs/clock-behind" методом "POST"
    Тогда API возвращает HTTP-статус "202"
    Когда клиент делает GET-запрос на "/jobs/clock-behind?wait=1"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"state":"DONE"}
      """
    Когда клиент делает GET-запрос на "http://platform-mock:8080/demo/ledger?subscriberId=tel:803"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"requestCount":0,"chargeCount":0}
      """

  Сценарий: При совпадении времени с учётом точности отписка имеет приоритет, а более поздняя регистрация восстанавливает подписку
    Дано в заголовке запроса "Content-Type" указано значение "application/json"
    И у клиента указано тело запроса:
      """
      {"subscriberId":"tel:804","status":"REGISTERED","timeStamp":"2020-05-01T10:00:00.858000Z"}
      """
    Когда клиент отправляет запрос на "http://platform-mock:8080/demo/notify" методом "POST"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"statusCode":"S1000"}
      """
    Дано в заголовке запроса "Content-Type" указано значение "application/json"
    И у клиента указано тело запроса:
      """
      {"subscriberId":"tel:804","status":"UNREGISTERED","timeStamp":"2020-05-01T10:00:00Z"}
      """
    Когда клиент отправляет запрос на "http://platform-mock:8080/demo/notify" методом "POST"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"statusCode":"S1000"}
      """
    Дано в заголовке запроса "Content-Type" указано значение "application/json"
    И у клиента указано тело запроса:
      """
      {"subscriberId":"tel:804","status":"REGISTERED","timeStamp":"2020-05-01T10:00:00.990000Z"}
      """
    Когда клиент отправляет запрос на "http://platform-mock:8080/demo/notify" методом "POST"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"statusCode":"S1000"}
      """
    Когда клиент делает GET-запрос на "/status?subscriberId=tel:804"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"state":"INACTIVE"}
      """
    Когда клиент отправляет запрос на "/jobs/same-second" методом "POST"
    Тогда API возвращает HTTP-статус "202"
    Когда клиент делает GET-запрос на "/jobs/same-second?wait=1"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"state":"DONE"}
      """
    Когда клиент делает GET-запрос на "http://platform-mock:8080/demo/ledger?subscriberId=tel:804"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"chargeCount":0}
      """
    Дано в заголовке запроса "Content-Type" указано значение "application/json"
    И у клиента указано тело запроса:
      """
      {"subscriberId":"tel:804","status":"REGISTERED","timeStamp":"2020-05-01T10:00:01.100000Z"}
      """
    Когда клиент отправляет запрос на "http://platform-mock:8080/demo/notify" методом "POST"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"statusCode":"S1000"}
      """
    Когда клиент делает GET-запрос на "/status?subscriberId=tel:804"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"state":"ACTIVE"}
      """
    Дано в заголовке запроса "Content-Type" указано значение "application/json"
    И у клиента указано тело запроса:
      """
      {"subscriberId":"tel:804","status":"UNREGISTERED","timeStamp":"2020-05-01T10:00:01.050000Z"}
      """
    Когда клиент отправляет запрос на "http://platform-mock:8080/demo/notify" методом "POST"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"statusCode":"S1000"}
      """
    Когда клиент делает GET-запрос на "/status?subscriberId=tel:804"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"state":"ACTIVE"}
      """
    Дано в заголовке запроса "Content-Type" указано значение "application/json"
    И у клиента указано тело запроса:
      """
      {"subscriberId":"tel:804","message":"STOP"}
      """
    Когда клиент отправляет запрос на "http://platform-mock:8080/demo/mo" методом "POST"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"statusCode":"S1000"}
      """

  @confirmed-stop
  Сценарий: После отказа в отправке прощального SMS повторный STOP доставляет его один раз, списания остаются отключёнными
    Дано в заголовке запроса "Content-Type" указано значение "application/json"
    И у клиента указано тело запроса:
      """
      {"subscriberId":"tel:805"}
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
      {"subscriberId":"tel:805","fault":"rejectSms"}
      """
    Когда клиент отправляет запрос на "http://platform-mock:8080/demo/behavior" методом "POST"
    Тогда API возвращает HTTP-статус "200"
    Дано в заголовке запроса "Content-Type" указано значение "application/json"
    И у клиента указано тело запроса:
      """
      {"subscriberId":"tel:805","message":"STOP"}
      """
    Когда клиент отправляет запрос на "http://platform-mock:8080/demo/mo" методом "POST"
    Тогда API возвращает HTTP-статус "502"
    Когда клиент делает GET-запрос на "/status?subscriberId=tel:805"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"state":"INACTIVE"}
      """
    Когда клиент делает GET-запрос на "http://platform-mock:8080/demo/ledger?subscriberId=tel:805"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"chargeCount":0,"smsCount":1,"subscription":"UNREGISTERED"}
      """
    Дано в заголовке запроса "Content-Type" указано значение "application/json"
    И у клиента указано тело запроса:
      """
      {"subscriberId":"tel:805","fault":"none"}
      """
    Когда клиент отправляет запрос на "http://platform-mock:8080/demo/behavior" методом "POST"
    Тогда API возвращает HTTP-статус "200"
    Дано в заголовке запроса "Content-Type" указано значение "application/json"
    И у клиента указано тело запроса:
      """
      {"subscriberId":"tel:805","message":"STOP"}
      """
    Когда клиент отправляет запрос на "http://platform-mock:8080/demo/mo" методом "POST"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"statusCode":"S1000"}
      """
    Дано в заголовке запроса "Content-Type" указано значение "application/json"
    И у клиента указано тело запроса:
      """
      {"subscriberId":"tel:805","message":"STOP"}
      """
    Когда клиент отправляет запрос на "http://platform-mock:8080/demo/mo" методом "POST"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"statusCode":"S1000"}
      """
    Когда клиент отправляет запрос на "/jobs/after-goodbye-retry" методом "POST"
    Тогда API возвращает HTTP-статус "202"
    Когда клиент делает GET-запрос на "/jobs/after-goodbye-retry?wait=1"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"state":"DONE"}
      """
    Когда клиент делает GET-запрос на "http://platform-mock:8080/demo/ledger?subscriberId=tel:805"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"chargeCount":0,"requestCount":0,"smsCount":2,"sms":["Welcome to Daily Pass","Goodbye from Daily Pass"]}
      """

  Сценарий: При потере подтверждения прощального SMS повторный STOP не отправляет его снова
    Дано в заголовке запроса "Content-Type" указано значение "application/json"
    И у клиента указано тело запроса:
      """
      {"subscriberId":"tel:806"}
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
      {"subscriberId":"tel:806","fault":"loseSmsReply"}
      """
    Когда клиент отправляет запрос на "http://platform-mock:8080/demo/behavior" методом "POST"
    Тогда API возвращает HTTP-статус "200"
    Дано в заголовке запроса "Content-Type" указано значение "application/json"
    И у клиента указано тело запроса:
      """
      {"subscriberId":"tel:806","message":"STOP"}
      """
    Когда клиент отправляет запрос на "http://platform-mock:8080/demo/mo" методом "POST"
    Тогда API возвращает HTTP-статус "502"
    Когда клиент делает GET-запрос на "/status?subscriberId=tel:806"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"state":"INACTIVE"}
      """
    Дано в заголовке запроса "Content-Type" указано значение "application/json"
    И у клиента указано тело запроса:
      """
      {"subscriberId":"tel:806","fault":"none"}
      """
    Когда клиент отправляет запрос на "http://platform-mock:8080/demo/behavior" методом "POST"
    Тогда API возвращает HTTP-статус "200"
    Дано в заголовке запроса "Content-Type" указано значение "application/json"
    И у клиента указано тело запроса:
      """
      {"subscriberId":"tel:806","message":"STOP"}
      """
    Когда клиент отправляет запрос на "http://platform-mock:8080/demo/mo" методом "POST"
    Тогда API возвращает HTTP-статус "502"
    Когда клиент делает GET-запрос на "http://platform-mock:8080/demo/ledger?subscriberId=tel:806"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"chargeCount":0,"smsCount":2,"sms":["Welcome to Daily Pass","Goodbye from Daily Pass"]}
      """

  @without-barrier
  Сценарий: Без гарантии отмены незавершённого списания сервис не подтверждает STOP
    Дано в заголовке запроса "Content-Type" указано значение "application/json"
    И у клиента указано тело запроса:
      """
      {"subscriberId":"tel:807"}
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
      {"subscriberId":"tel:807","fault":"loseReply"}
      """
    Когда клиент отправляет запрос на "http://platform-mock:8080/demo/behavior" методом "POST"
    Тогда API возвращает HTTP-статус "200"
    Когда клиент отправляет запрос на "/jobs/uncertain-external-debit" методом "POST"
    Тогда API возвращает HTTP-статус "202"
    Когда клиент делает GET-запрос на "/jobs/uncertain-external-debit?wait=1"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"state":"DONE"}
      """
    Когда клиент делает GET-запрос на "/audit?subscriberId=tel:807"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"attempts":[{"status":"UNKNOWN"}]}
      """
    Дано в заголовке запроса "Content-Type" указано значение "application/json"
    И у клиента указано тело запроса:
      """
      {"subscriberId":"tel:807","message":"STOP"}
      """
    Когда клиент отправляет запрос на "http://platform-mock:8080/demo/mo" методом "POST"
    Тогда API возвращает HTTP-статус "502"
    Когда клиент делает GET-запрос на "/status?subscriberId=tel:807"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"state":"STOPPING"}
      """
    Когда клиент отправляет запрос на "/jobs/external-post-stop" методом "POST"
    Тогда API возвращает HTTP-статус "202"
    Когда клиент делает GET-запрос на "/jobs/external-post-stop?wait=1"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"state":"DONE"}
      """
    Когда клиент делает GET-запрос на "http://platform-mock:8080/demo/ledger?subscriberId=tel:807"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"chargeCount":1,"requestCount":1,"subscription":"UNREGISTERED","smsCount":1}
      """

  Сценарий: Повторное подключение не возобновляет запрос на списание, отозванный при STOP
    Дано в заголовке запроса "Content-Type" указано значение "application/json"
    И у клиента указано тело запроса:
      """
      {"subscriberId":"tel:808"}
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
      {"subscriberId":"tel:808","fault":"holdBeforeDebit"}
      """
    Когда клиент отправляет запрос на "http://platform-mock:8080/demo/behavior" методом "POST"
    Тогда API возвращает HTTP-статус "200"
    Когда клиент отправляет запрос на "/jobs/queued-before-renewal" методом "POST"
    Тогда API возвращает HTTP-статус "202"
    Когда клиент делает GET-запрос на "/jobs/queued-before-renewal?wait=1"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"state":"DONE"}
      """
    Когда клиент делает GET-запрос на "/audit?subscriberId=tel:808"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"attempts":[{"status":"UNKNOWN"}]}
      """
    Когда клиент делает GET-запрос на "http://platform-mock:8080/demo/ledger?subscriberId=tel:808"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"chargeCount":0,"requestCount":1,"codes":["RECEIVED"]}
      """
    Дано в заголовке запроса "Content-Type" указано значение "application/json"
    И у клиента указано тело запроса:
      """
      {"subscriberId":"tel:808","message":"STOP"}
      """
    Когда клиент отправляет запрос на "http://platform-mock:8080/demo/mo" методом "POST"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"statusCode":"S1000"}
      """
    Когда клиент делает GET-запрос на "/status?subscriberId=tel:808"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"state":"INACTIVE"}
      """
    Когда клиент делает GET-запрос на "http://platform-mock:8080/demo/ledger?subscriberId=tel:808"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"chargeCount":0,"subscription":"UNREGISTERED","codes":["REVOKED"]}
      """
    Дано в заголовке запроса "Content-Type" указано значение "application/json"
    И у клиента указано тело запроса:
      """
      {"subscriberId":"tel:808"}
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
      {"subscriberId":"tel:808","fault":"none"}
      """
    Когда клиент отправляет запрос на "http://platform-mock:8080/demo/behavior" методом "POST"
    Тогда API возвращает HTTP-статус "200"
    Когда клиент делает GET-запрос на "http://platform-mock:8080/demo/ledger?subscriberId=tel:808&waitForDebit=1"
    Тогда API возвращает HTTP-статус "200"
    И ответ содержит JSON:
      """
      {"requestCount":1,"chargeCount":0,"codes":["E1308"]}
      """
    Дано в заголовке запроса "Content-Type" указано значение "application/json"
    И у клиента указано тело запроса:
      """
      {"subscriberId":"tel:808","message":"STOP"}
      """
    Когда клиент отправляет запрос на "http://platform-mock:8080/demo/mo" методом "POST"
    Тогда API возвращает HTTP-статус "200"

  @next-day
  Сценарий: Отписка сохраняется после перезапуска, запоздалой регистрации и смены расчётного дня
    Дано в заголовке запроса "Content-Type" указано значение "application/json"
    И у клиента указано тело запроса:
      """
      {"subscriberId":"tel:801","status":"REGISTERED","timeStamp":"2099-12-01T10:00:00Z"}
      """
    Когда клиент отправляет запрос на "http://platform-mock:8080/demo/notify" методом "POST"
    Тогда API возвращает HTTP-статус "200"
    Когда клиент отправляет запрос на "/jobs/next-day-after-stop" методом "POST"
    Тогда API возвращает HTTP-статус "202"
    Когда клиент делает GET-запрос на "/jobs/next-day-after-stop?wait=1"
    Тогда ответ содержит JSON:
      """
      {"state":"DONE"}
      """
    Когда клиент делает GET-запрос на "/status?subscriberId=tel:801"
    Тогда ответ содержит JSON:
      """
      {"state":"INACTIVE"}
      """
    Когда клиент делает GET-запрос на "http://platform-mock:8080/demo/ledger?subscriberId=tel:801"
    Тогда ответ содержит JSON:
      """
      {"chargeCount":0,"requestCount":1,"codes":["E1308"],"smsCount":2}
      """
