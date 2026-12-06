<?php
declare(strict_types=1);

use Behat\Behat\Context\TranslatableContext;

final class HttpStepTranslations implements TranslatableContext
{
    public static function getTranslationResources(): array
    {
        return [__DIR__ . '/../i18n/ru.yml'];
    }
}
