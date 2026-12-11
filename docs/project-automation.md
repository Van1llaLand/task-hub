# Автоматизация Development Hub

## Правила автоматизации

- Формы `task-hub` добавляют issue в Development Hub сразу, когда у автора есть право записи в Project. Для остальных авторов, повторно открытых и перенесённых issues используется `Add issues to Development Hub` после настройки секрета Actions.
- Новые sub-issues автоматически добавляются в тот же Project.
- Добавленный issue получает Status `Inbox`.
- Повторно открытый issue получает Status `Triage`.

## Технические задачи

Задачи из остальных репозиториев попадают в Project как sub-issues. Отдельные прямые issues можно добавить вручную.

Поля `Направление`, `Ответственная команда` и `Приоритет` заполняет reviewer во время Triage. Автоматический переход закрытого issue в `Done` выключен, чтобы закрытие отклонённой задачи не перезаписывало Status `Rejected`. Автоматический переход merged pull request в `Done` также выключен: задачи сборки должны сначала пройти `Ready for Verification`.

## Синхронизация с issue

GitHub Action каждые пять минут переносит рабочий этап из Project в label самой issue:

| Status | Label |
| --- | --- |
| `Inbox`, `Triage` | `needs-triage` |
| `Ready` | `готово к работе` |
| `In Progress` | `в работе` |
| `Review` | `ревью` |
| `Ready for Verification` | `проверка` |
| `Deferred` | `отложено` |
| `Rejected` | `rejected` |
| `Done` | статусный label удаляется |

У issue остаётся только один статусный label. `blocked`, `security`, `duplicate` и другие смысловые labels не изменяются. При `Done` issue закрывается как выполненная. Pull requests эта автоматизация не изменяет.

### Встроенный статус GitHub Issue

В Development Hub меняйте этап через поле `Status`. При синхронизации статус самой issue обновляется по этапу доски.

| Этап Development Hub | Статус GitHub Issue |
| --- | --- |
| `Inbox`, `Triage`, `Deferred` | `Backlog` |
| `Ready` | `Todo` |
| `In Progress` | `In progress` |
| `Review`, `Ready for Verification` | `In review` |
| `Done` | `Done` после закрытия |
| `Rejected` | `Not planned` после добавления причины и закрытия |

`Duplicate` выбирайте на самой issue и указывайте исходную задачу. Синхронизация пропускает закрытые дубликаты. Публичный предпросмотр статусов работает в репозиториях, где GitHub уже включил эту функцию.

### Отклонение

Label `rejected` ставится всегда. Причину можно записать в поле Project `Причина решения` или отдельным комментарием issue в формате `Причина отклонения: текст`.

- Если причина найдена, открытая issue закрывается как `not planned`.
- Если причины нет, issue остаётся открытой с label `rejected`.
- Reviewer может самостоятельно написать причину и закрыть issue: автоматизация не откроет её повторно и не продублирует комментарий.
- Если причина добавлена позже, issue закроется при следующем запуске.

Синхронизацию можно запустить вручную через Actions → `Sync Project status to issues` → `Run workflow`.

### Доступ автоматизации

В настройках Actions репозитория `task-hub` добавьте секрет `PROJECT_SYNC_TOKEN`. Используйте отдельный fine-grained PAT с доступом к организации Van1llaLand и её проекту (`Projects: read and write`), а также к связанным репозиториям (`Issues: read and write`, `Metadata: read`). Оба workflow используют этот секрет. Синхронизация запрашивает у встроенного токена только `contents: read` для checkout.
