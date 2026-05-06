# EBOOKS - COMO USAR

Este projeto e uma fabrica editorial paralela ao sistema de YouTube.

Ele foi organizado para produzir:

- livro melancolico
- conteudos para reels e tiktok
- textos para videos narrados
- prompts de imagens em ingles
- prompt principal de capa
- revisao final com relatorio

## Base fixa do projeto

Antes de qualquer nova pasta, existem dois arquivos permanentes:

- `PERSONA_PADRAO.md`
- `LISTA_IDEIAS_E_CONTEUDOS.md`

Esses arquivos definem a ancora do sistema.

Eles nao devem ser recriados dentro de cada novo projeto.

## Regra principal de uso comigo no Codex

O fluxo correto na conversa e:

0. Rodar o codigo de inicializacao.
1. Eu te perguntar o tema.
2. Depois que voce responder, eu sigo as etapas uma por vez.

## Ordem oficial do pipeline

0. Rodar a inicializacao.
1. Perguntar ou definir o tema.
2. Criar o personagem.
3. Fazer a pesquisa da historia.
4. Escrever o ebook ou livro.
5. Gerar os conteudos para reels e tiktok.
6. Gerar os textos para videos narrados.
7. Gerar os prompts de imagens em ingles.
8. Gerar 1 prompt principal para a capa do livro.
9. Fazer a analise final, os ajustes e entregar o relatorio.

## Regras centrais

- o narrador e sempre um senhor
- o tom e pesado, melancolico e sem final feliz
- a amada ja morreu quando a narracao principal comeca
- a perda aconteceu em acidente de carro
- escrever e a unica forma de suportar a dor
- o sistema nao recria a persona base
- o sistema nao recria a lista global de ideias
- o livro e a peca principal de tudo
- repeticoes de palavras, trechos e imagens devem ser reduzidas ao maximo

## Entrar na pasta do sistema

```powershell
cd C:\Users\Usuario\Desktop\EBOOKS\AGENTES_EBOOKS
```

## Passo 0 - Inicializacao

Use para preparar a pasta do projeto sem rodar nenhum agente.

Se voce nao passar `-Tema`, o terminal pergunta o tema.

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File ".\acionar_criacao_ebook.ps1" -Etapa inicializacao -AbrirPasta
```

Ou com um tema ja definido:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File ".\acionar_criacao_ebook.ps1" -Tema "A Tarde em que Helena Nao Voltou" -Etapa inicializacao -AbrirPasta
```

## Validar configuracao

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File ".\acionar_criacao_ebook.ps1" -ValidarConfiguracao
```

## Rodar o processo completo

Use quando o tema ja estiver escolhido e voce quiser executar tudo em sequencia.

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File ".\acionar_criacao_ebook.ps1" -Tema "A Tarde em que Helena Nao Voltou" -Etapa tudo -ExecutarCodex -AbrirPasta
```

## Rodar etapa por etapa

### 1. Personagem

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File ".\acionar_criacao_ebook.ps1" -Tema "A Tarde em que Helena Nao Voltou" -Etapa personagem -ExecutarCodex -AbrirPasta
```

### 2. Pesquisa

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File ".\acionar_criacao_ebook.ps1" -Tema "A Tarde em que Helena Nao Voltou" -Etapa pesquisa -ExecutarCodex -AbrirPasta
```

### 3. Livro

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File ".\acionar_criacao_ebook.ps1" -Tema "A Tarde em que Helena Nao Voltou" -Etapa livro -ExecutarCodex -AbrirPasta
```

### 4. Social

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File ".\acionar_criacao_ebook.ps1" -Tema "A Tarde em que Helena Nao Voltou" -Etapa social -ExecutarCodex -AbrirPasta
```

### 5. Videos narrados

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File ".\acionar_criacao_ebook.ps1" -Tema "A Tarde em que Helena Nao Voltou" -Etapa videos -ExecutarCodex -AbrirPasta
```

### 6. Imagens

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File ".\acionar_criacao_ebook.ps1" -Tema "A Tarde em que Helena Nao Voltou" -Etapa imagens -ExecutarCodex -AbrirPasta
```

### 7. Capa

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File ".\acionar_criacao_ebook.ps1" -Tema "A Tarde em que Helena Nao Voltou" -Etapa capa -ExecutarCodex -AbrirPasta
```

### 8. Final

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File ".\acionar_criacao_ebook.ps1" -Tema "A Tarde em que Helena Nao Voltou" -Etapa final -ExecutarCodex -AbrirPasta
```

## O que cada projeto gera

- `pesquisa/tema_definido.md`
- `personagem/perfil_personagem.md`
- `personagem/biblia_personagem.md`
- `pesquisa/pesquisa_historia.md`
- `livro/outline_livro.md`
- `livro/livro_rascunho.md`
- `livro/poemas_melancolicos.md`
- `social/plano_publicacoes.md`
- `social/conteudos_tiktok_reels.md`
- `social/legendas_descricoes.md`
- `videos/plano_videos_narrados.md`
- `videos/textos_videos_narrados.md`
- `imagens/guia_visual_personagem.md`
- `imagens/prompts_cenas_en.txt`
- `imagens/prompt_capa_livro_en.txt`
- `final/livro_final.md`
- `final/social_final.md`
- `final/videos_narrados_final.md`
- `final/prompts_visuais_finais_en.txt`
- `final/prompt_capa_final_en.txt`
- `final/relatorio_final.md`

## Logs gerados

- `logs/01_personagem_codex.log`
- `logs/02_pesquisa_codex.log`
- `logs/03_livro_codex.log`
- `logs/04_social_codex.log`
- `logs/05_videos_codex.log`
- `logs/06_imagens_codex.log`
- `logs/07_capa_codex.log`
- `logs/08_final_codex.log`

## Caminho manual do Codex

Se o sistema nao achar o `codex.exe` sozinho, use:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File ".\acionar_criacao_ebook.ps1" -Tema "A Tarde em que Helena Nao Voltou" -Etapa tudo -ExecutarCodex -CodexPath "C:\caminho\para\codex.exe"
```
