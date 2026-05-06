# SISTEMA DE PRODUCAO AUTOMATIZADA DE EBOOKS

## Localizacao

As regras e o script ficam em:

`C:\Users\Usuario\Desktop\EBOOKS\AGENTES_EBOOKS`

Os projetos ficam em:

`C:\Users\Usuario\Desktop\EBOOKS\ebooks`

## Base fixa

Os arquivos abaixo vivem na raiz de `EBOOKS` e nao devem ser recriados por projeto:

- `PERSONA_PADRAO.md`
- `LISTA_IDEIAS_E_CONTEUDOS.md`

## Agentes ativos

Cada agente possui exatamente 6 arquivos `.md`.

1. `agente_personagem`
2. `agente_pesquisa_conteudo`
3. `agente_escritor_ebook`
4. `agente_social_curtos`
5. `agente_videos_narrados`
6. `agente_prompts_personagem`
7. `agente_capa_livro`
8. `agente_analise_final`

## Ordem obrigatoria

0. inicializacao
1. tema
2. personagem
3. pesquisa
4. livro
5. social
6. videos narrados
7. imagens
8. capa
9. final

## Arquivos principais por projeto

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

## Comandos principais

Validar:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File ".\acionar_criacao_ebook.ps1" -ValidarConfiguracao
```

Inicializar:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File ".\acionar_criacao_ebook.ps1" -Tema "A Tarde em que Helena Nao Voltou" -Etapa inicializacao -AbrirPasta
```

Rodar tudo:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File ".\acionar_criacao_ebook.ps1" -Tema "A Tarde em que Helena Nao Voltou" -Etapa tudo -ExecutarCodex -AbrirPasta
```
