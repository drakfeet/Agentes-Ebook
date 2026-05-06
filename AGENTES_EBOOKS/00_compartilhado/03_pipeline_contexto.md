# CONTEXTO DO PIPELINE

Este sistema nao recria a base editorial a cada projeto.

## Base fixa

Os arquivos abaixo ficam na raiz de `EBOOKS` e sao permanentes:

- `PERSONA_PADRAO.md`
- `LISTA_IDEIAS_E_CONTEUDOS.md`

Eles servem como ancora. Nao devem ser regenerados dentro de cada nova pasta de projeto.

## Ordem obrigatoria

0. rodar a inicializacao
1. perguntar ou definir o tema
2. criar o personagem do projeto com base na persona padrao
3. pesquisar a historia do tema escolhido
4. escrever o livro
5. gerar os conteudos para reels e tiktok
6. gerar os textos para videos narrados
7. gerar prompts de imagens em ingles
8. gerar um prompt principal para a capa
9. fazer analise final, ajustes e relatorio

## Pasta do projeto

Cada projeto fica em:

`C:\Users\Usuario\Desktop\EBOOKS\ebooks`

## Arquivos principais do projeto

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

## Regra de execucao

Cada agente deve ler apenas o necessario para sua etapa.

Nenhum agente deve criar uma nova lista de ideias global ou uma nova persona base global dentro da pasta do projeto.
