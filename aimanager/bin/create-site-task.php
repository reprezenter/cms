<?php

use AIManager\Repository\TaskRepository;

require __DIR__ . '/../src/Repository/TaskRepository.php';

$pdo = require __DIR__ . '/../bootstrap.php';

$tasks = new TaskRepository($pdo);

$id = $tasks->create([
    'agent_id' => 1,
    'type' => 'site.build',
    'priority' => 10,
    'input' => [
        'topic' => 'Ezoteryka',
        'language' => 'pl',
        'instructions' => '
Stwórz nowoczesny portal ezoteryczny.

Tematyka:
- rozwój duchowy,
- medytacja,
- tarot,
- astrologia,
- numerologia.

Strona powinna wyglądać profesjonalnie i być skierowana
do osób zainteresowanych rozwojem duchowym.

Zadbaj o atrakcyjną stronę główną, przejrzystą nawigację
i wartościowe treści.
',
    ],
]);

echo "Created site build task: {$id}\n";
