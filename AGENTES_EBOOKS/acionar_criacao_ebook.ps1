param(
    [string]$Tema,
    [ValidateSet("estrutura", "inicializacao", "personagem", "pesquisa", "livro", "ebook", "social", "videos", "video", "narracao", "imagens", "visual", "capa", "final", "tudo")]
    [string]$Etapa = "estrutura",
    [switch]$ExecutarCodex,
    [switch]$AbrirPasta,
    [switch]$ValidarConfiguracao,
    [string]$CodexPath
)

$ErrorActionPreference = "Stop"
[Console]::OutputEncoding = [System.Text.Encoding]::UTF8
try { [Console]::InputEncoding = [System.Text.Encoding]::UTF8 } catch {}
try { & chcp.com 65001 > $null } catch {}

$AgentRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
$WorkspaceRoot = Split-Path -Parent $AgentRoot
$ProjectsRoot = Join-Path $WorkspaceRoot "ebooks"
$BasePersonaPath = Join-Path $WorkspaceRoot "PERSONA_PADRAO.md"
$BaseIdeasPath = Join-Path $WorkspaceRoot "LISTA_IDEIAS_E_CONTEUDOS.md"

function Get-NormalizedStage {
    param([string]$Stage)
    switch ($Stage.Trim().ToLowerInvariant()) {
        "inicializacao" { "estrutura" }
        "ebook" { "livro" }
        "video" { "videos" }
        "narracao" { "videos" }
        "visual" { "imagens" }
        default { $Stage.Trim().ToLowerInvariant() }
    }
}

function New-SafeFolderName {
    param([string]$Name)
    $safe = $Name.Trim()
    foreach ($char in [System.IO.Path]::GetInvalidFileNameChars()) { $safe = $safe.Replace($char, "-") }
    $safe = ($safe -replace "\s+", " ").Trim().Trim(".")
    if ([string]::IsNullOrWhiteSpace($safe)) { throw "Tema invalido." }
    if ($safe.Length -gt 90) { $safe = $safe.Substring(0, 90).Trim() }
    return $safe
}

function Test-AgentFiles {
    param([string]$BasePath)
    foreach ($baseFile in @($BasePersonaPath, $BaseIdeasPath)) {
        if (-not (Test-Path -LiteralPath $baseFile)) { throw "Arquivo base obrigatorio nao encontrado: $baseFile" }
    }
    $sharedPath = Join-Path $BasePath "00_compartilhado"
    if (-not (Test-Path -LiteralPath $sharedPath)) { throw "Pasta compartilhada obrigatoria nao encontrada: $sharedPath" }
    $agentFolders = @(
        "agente_personagem",
        "agente_pesquisa_conteudo",
        "agente_escritor_ebook",
        "agente_social_curtos",
        "agente_videos_narrados",
        "agente_prompts_personagem",
        "agente_capa_livro",
        "agente_analise_final"
    )
    foreach ($folder in $agentFolders) {
        $folderPath = Join-Path $BasePath $folder
        if (-not (Test-Path -LiteralPath $folderPath)) { throw "Pasta de agente obrigatoria nao encontrada: $folderPath" }
        $files = Get-ChildItem -LiteralPath $folderPath -File -Filter "*.md"
        if ($files.Count -ne 6) { throw "A pasta $folder deve ter exatamente 6 arquivos .md. Encontrados: $($files.Count)" }
    }
}

function Get-AgentInstructionList {
    param([string]$BasePath, [string]$AgentFolder)
    $items = @(
        "00_compartilhado/01_publico_leitor.md",
        "00_compartilhado/02_estilo_global.md",
        "00_compartilhado/03_pipeline_contexto.md"
    )
    foreach ($file in (Get-ChildItem -LiteralPath (Join-Path $BasePath $AgentFolder) -File -Filter "*.md" | Sort-Object Name)) {
        $items += "$AgentFolder/$($file.Name)"
    }
    return ($items | ForEach-Object { "- $_" }) -join "`r`n"
}

function New-EbookProject {
    param([string]$Topic, [string]$DestinationRoot)
    $projectDir = Join-Path $DestinationRoot (New-SafeFolderName -Name $Topic)
    foreach ($folder in @("personagem", "pesquisa", "livro", "social", "videos", "imagens", "final", "logs")) {
        New-Item -ItemType Directory -Force -Path (Join-Path $projectDir $folder) | Out-Null
    }
    $paths = [ordered]@{
        ProjectDir = $projectDir
        Briefing = Join-Path $projectDir "briefing_tema.txt"
        Status = Join-Path $projectDir "status_producao.txt"
        TemaDefinido = Join-Path $projectDir "pesquisa\tema_definido.md"
        PerfilPersonagem = Join-Path $projectDir "personagem\perfil_personagem.md"
        BibliaPersonagem = Join-Path $projectDir "personagem\biblia_personagem.md"
        PesquisaHistoria = Join-Path $projectDir "pesquisa\pesquisa_historia.md"
        OutlineLivro = Join-Path $projectDir "livro\outline_livro.md"
        LivroRascunho = Join-Path $projectDir "livro\livro_rascunho.md"
        PoemasMelancolicos = Join-Path $projectDir "livro\poemas_melancolicos.md"
        PlanoPublicacoes = Join-Path $projectDir "social\plano_publicacoes.md"
        ConteudosCurtos = Join-Path $projectDir "social\conteudos_tiktok_reels.md"
        LegendasDescricoes = Join-Path $projectDir "social\legendas_descricoes.md"
        PlanoVideosNarrados = Join-Path $projectDir "videos\plano_videos_narrados.md"
        TextosVideosNarrados = Join-Path $projectDir "videos\textos_videos_narrados.md"
        GuiaVisual = Join-Path $projectDir "imagens\guia_visual_personagem.md"
        PromptsCenas = Join-Path $projectDir "imagens\prompts_cenas_en.txt"
        PromptCapa = Join-Path $projectDir "imagens\prompt_capa_livro_en.txt"
        LivroFinal = Join-Path $projectDir "final\livro_final.md"
        SocialFinal = Join-Path $projectDir "final\social_final.md"
        VideosNarradosFinal = Join-Path $projectDir "final\videos_narrados_final.md"
        PromptsFinais = Join-Path $projectDir "final\prompts_visuais_finais_en.txt"
        CapaFinal = Join-Path $projectDir "final\prompt_capa_final_en.txt"
        RelatorioFinal = Join-Path $projectDir "final\relatorio_final.md"
    }
    foreach ($path in $paths.Values) {
        if (($path -like "*.md") -or ($path -like "*.txt")) {
            if (-not (Test-Path -LiteralPath $path)) { New-Item -ItemType File -Path $path | Out-Null }
        }
    }
    Set-Content -LiteralPath $paths.TemaDefinido -Value $Topic -Encoding UTF8
    Set-Content -LiteralPath $paths.Briefing -Encoding UTF8 -Value @"
Tema escolhido: $Topic
Base fixa:
- $BasePersonaPath
- $BaseIdeasPath
Projeto: $projectDir
"@
    if (-not (Test-Path -LiteralPath $paths.Status)) { Set-Content -LiteralPath $paths.Status -Value "Status inicial: estrutura criada." -Encoding UTF8 }
    return $paths
}

function Add-Status { param([string]$StatusFile, [string]$Message) Add-Content -LiteralPath $StatusFile -Value "[$(Get-Date -Format "yyyy-MM-dd HH:mm:ss")] $Message" -Encoding UTF8 }

function Test-FileHasContent {
    param([string]$Path, [int]$MinLength = 40)
    if (-not (Test-Path -LiteralPath $Path)) { return $false }
    return ((Get-Item -LiteralPath $Path).Length -gt $MinLength)
}

function Resolve-CodexCli {
    param([string]$PreferredPath)
    if (-not [string]::IsNullOrWhiteSpace($PreferredPath)) {
        if (Test-Path -LiteralPath $PreferredPath) { return (Resolve-Path -LiteralPath $PreferredPath).Path }
        throw "O caminho informado em -CodexPath nao existe: $PreferredPath"
    }
    $codexCommand = Get-Command codex -ErrorAction SilentlyContinue
    if ($codexCommand) { return $codexCommand.Source }
    $roots = @(
        (Join-Path $env:USERPROFILE ".vscode\extensions"),
        (Join-Path $env:USERPROFILE ".vscode-insiders\extensions"),
        (Join-Path $env:USERPROFILE ".cursor\extensions"),
        (Join-Path $env:USERPROFILE ".windsurf\extensions")
    )
    foreach ($root in $roots) {
        if (-not (Test-Path -LiteralPath $root)) { continue }
        foreach ($extension in (Get-ChildItem -LiteralPath $root -Directory -Filter "openai.chatgpt*" -ErrorAction SilentlyContinue | Sort-Object LastWriteTime -Descending)) {
            $candidate = Join-Path $extension.FullName "bin\windows-x86_64\codex.exe"
            if (Test-Path -LiteralPath $candidate) { return $candidate }
        }
    }
    throw "Codex CLI nao encontrado. Use -CodexPath se necessario."
}

function ConvertTo-CmdArgument { param([string]$Value) '"' + ($Value -replace '"', '\"') + '"' }

function Invoke-CodexAgent {
    param([string]$Prompt, [string]$AgentPath, [string]$ProjectPath, [string]$LogFile, [string]$CodexExecutable)
    $resolvedCodex = Resolve-CodexCli -PreferredPath $CodexExecutable
    $arguments = @("--search", "--ask-for-approval", "never", "exec", "--skip-git-repo-check", "-C", $AgentPath, "--add-dir", $WorkspaceRoot, "--add-dir", $ProjectPath, "--sandbox", "danger-full-access", "-")
    $tempPrompt = [System.IO.Path]::GetTempFileName()
    try {
        Set-Content -LiteralPath $tempPrompt -Value $Prompt -Encoding UTF8
        $cmdParts = @((ConvertTo-CmdArgument -Value $resolvedCodex))
        foreach ($argument in $arguments) { $cmdParts += (ConvertTo-CmdArgument -Value $argument) }
        $cmdLine = ($cmdParts -join " ") + " < " + (ConvertTo-CmdArgument -Value $tempPrompt) + " 2>&1"
        Write-Host "Codex em execucao. Log: $LogFile" -ForegroundColor Yellow
        & $env:ComSpec /d /s /c $cmdLine | Tee-Object -FilePath $LogFile
        if ($LASTEXITCODE -ne 0) { throw "Codex terminou com erro. Veja o log: $LogFile" }
    } finally {
        if (Test-Path -LiteralPath $tempPrompt) { Remove-Item -LiteralPath $tempPrompt -Force -ErrorAction SilentlyContinue }
    }
}

function New-StagePrompt {
    param([string]$Stage, [string]$Topic, [System.Collections.IDictionary]$Paths)
    switch ($Stage) {
        "personagem" {
            $docs = Get-AgentInstructionList -BasePath $AgentRoot -AgentFolder "agente_personagem"
            return @"
Etapa: PERSONAGEM
Tema: $Topic
Leia obrigatoriamente:
$docs
- $BasePersonaPath
- $BaseIdeasPath
- $($Paths.TemaDefinido)

Tarefa:
- usar a base oficial sem recriar persona global
- definir Otavio e Helena neste volume
- definir culpa central, objeto simbolico e recorte emocional
- gravar em $($Paths.PerfilPersonagem) e $($Paths.BibliaPersonagem)
"@
        }
        "pesquisa" {
            $docs = Get-AgentInstructionList -BasePath $AgentRoot -AgentFolder "agente_pesquisa_conteudo"
            return @"
Etapa: PESQUISA
Tema: $Topic
Leia obrigatoriamente:
$docs
- $BasePersonaPath
- $BaseIdeasPath
- $($Paths.TemaDefinido)
- $($Paths.PerfilPersonagem)
- $($Paths.BibliaPersonagem)

Tarefa:
- pesquisar apenas a historia do tema escolhido
- aprofundar luto, culpa, memoria, rotina e objeto simbolico
- nao criar novo catalogo de ideias
- gravar tudo em $($Paths.PesquisaHistoria)
"@
        }
        "livro" {
            $docs = Get-AgentInstructionList -BasePath $AgentRoot -AgentFolder "agente_escritor_ebook"
            return @"
Etapa: LIVRO
Tema: $Topic
Leia obrigatoriamente:
$docs
- $BasePersonaPath
- $BaseIdeasPath
- $($Paths.TemaDefinido)
- $($Paths.PerfilPersonagem)
- $($Paths.BibliaPersonagem)
- $($Paths.PesquisaHistoria)

Tarefa:
- escrever o livro em primeira pessoa com tom pesado e melancolico
- seguir a estrutura de 8 partes
- manter climax gradual e sem final feliz
- reduzir repeticoes de palavras, imagens e confissoes
- gravar em $($Paths.OutlineLivro), $($Paths.LivroRascunho) e $($Paths.PoemasMelancolicos)
"@
        }
        "social" {
            $docs = Get-AgentInstructionList -BasePath $AgentRoot -AgentFolder "agente_social_curtos"
            return @"
Etapa: SOCIAL
Tema: $Topic
Leia obrigatoriamente:
$docs
- $BasePersonaPath
- $BaseIdeasPath
- $($Paths.TemaDefinido)
- $($Paths.PerfilPersonagem)
- $($Paths.BibliaPersonagem)
- $($Paths.LivroRascunho)
- $($Paths.PoemasMelancolicos)

Tarefa:
- definir quantidade diaria de publicacoes
- criar ideias de videos, carrosseis, posts e descricoes
- criar ganchos de compra sem soar como anuncio barato
- evitar repetir os mesmos hooks ou as mesmas frases com palavras trocadas
- gravar em $($Paths.PlanoPublicacoes), $($Paths.ConteudosCurtos) e $($Paths.LegendasDescricoes)
"@
        }
        "videos" {
            $docs = Get-AgentInstructionList -BasePath $AgentRoot -AgentFolder "agente_videos_narrados"
            return @"
Etapa: VIDEOS NARRADOS
Tema: $Topic
Leia obrigatoriamente:
$docs
- $BasePersonaPath
- $BaseIdeasPath
- $($Paths.TemaDefinido)
- $($Paths.PerfilPersonagem)
- $($Paths.BibliaPersonagem)
- $($Paths.LivroRascunho)
- $($Paths.PoemasMelancolicos)
- $($Paths.PlanoPublicacoes)

Tarefa:
- criar textos narrados com base direta na historia
- variar ritmo, angulo e abertura entre os roteiros
- evitar repeticao entre um video e outro
- gravar em $($Paths.PlanoVideosNarrados) e $($Paths.TextosVideosNarrados)
"@
        }
        "imagens" {
            $docs = Get-AgentInstructionList -BasePath $AgentRoot -AgentFolder "agente_prompts_personagem"
            return @"
Etapa: IMAGENS
Tema: $Topic
Leia obrigatoriamente:
$docs
- $BasePersonaPath
- $BaseIdeasPath
- $($Paths.TemaDefinido)
- $($Paths.PerfilPersonagem)
- $($Paths.BibliaPersonagem)
- $($Paths.LivroRascunho)
- $($Paths.PlanoPublicacoes)
- $($Paths.ConteudosCurtos)

Tarefa:
- criar direcao visual do projeto
- gerar prompts em ingles para cenas, retratos e objetos
- manter o mesmo personagem em todas as imagens
- gravar em $($Paths.GuiaVisual) e $($Paths.PromptsCenas)
"@
        }
        "capa" {
            $docs = Get-AgentInstructionList -BasePath $AgentRoot -AgentFolder "agente_capa_livro"
            return @"
Etapa: CAPA
Tema: $Topic
Leia obrigatoriamente:
$docs
- $BasePersonaPath
- $BaseIdeasPath
- $($Paths.TemaDefinido)
- $($Paths.PerfilPersonagem)
- $($Paths.BibliaPersonagem)
- $($Paths.LivroRascunho)
- $($Paths.GuiaVisual)
- $($Paths.PromptsCenas)

Tarefa:
- criar um unico prompt principal em ingles para a capa
- fazer a capa parecer vendavel e melancolica
- gravar em $($Paths.PromptCapa)
"@
        }
        "final" {
            $docs = Get-AgentInstructionList -BasePath $AgentRoot -AgentFolder "agente_analise_final"
            return @"
Etapa: FINAL
Tema: $Topic
Leia obrigatoriamente:
$docs
- $BasePersonaPath
- $BaseIdeasPath
- $($Paths.TemaDefinido)
- $($Paths.PerfilPersonagem)
- $($Paths.BibliaPersonagem)
- $($Paths.PesquisaHistoria)
- $($Paths.OutlineLivro)
- $($Paths.LivroRascunho)
- $($Paths.PoemasMelancolicos)
- $($Paths.PlanoPublicacoes)
- $($Paths.ConteudosCurtos)
- $($Paths.PlanoVideosNarrados)
- $($Paths.TextosVideosNarrados)
- $($Paths.LegendasDescricoes)
- $($Paths.GuiaVisual)
- $($Paths.PromptsCenas)
- $($Paths.PromptCapa)

Tarefa:
- revisar, ajustar e consolidar tudo
- reduzir repeticoes cansativas no livro, no social e nos textos narrados
- entregar versoes finais limpas em $($Paths.LivroFinal), $($Paths.SocialFinal), $($Paths.VideosNarradosFinal), $($Paths.PromptsFinais) e $($Paths.CapaFinal)
- entregar relatorio final em $($Paths.RelatorioFinal)
- nao inventar final feliz
"@
        }
        default { throw "Etapa sem prompt: $Stage" }
    }
}

$Etapa = Get-NormalizedStage -Stage $Etapa

if ($ValidarConfiguracao) {
    Test-AgentFiles -BasePath $AgentRoot
    $resolvedCodex = $null
    try { $resolvedCodex = Resolve-CodexCli -PreferredPath $CodexPath } catch { $resolvedCodex = $null }
    Write-Host ""
    Write-Host "Configuracao valida." -ForegroundColor Green
    Write-Host "Pasta dos agentes: $AgentRoot"
    Write-Host "Pasta base dos projetos: $ProjectsRoot"
    Write-Host "Persona base: $BasePersonaPath"
    Write-Host "Lista base: $BaseIdeasPath"
    if ($resolvedCodex) { Write-Host "Codex CLI encontrado: $resolvedCodex" }
    else { Write-Host "Codex CLI nao encontrado automaticamente. Use -CodexPath se necessario." -ForegroundColor Yellow }
    return
}

if ([string]::IsNullOrWhiteSpace($Tema)) { $Tema = Read-Host "Digite o titulo do livro ou tema ja escolhido" }
$Tema = $Tema.Trim()
if ([string]::IsNullOrWhiteSpace($Tema)) { throw "Tema vazio." }

Test-AgentFiles -BasePath $AgentRoot
$paths = New-EbookProject -Topic $Tema -DestinationRoot $ProjectsRoot

Write-Host ""
Write-Host "Estrutura preparada com sucesso." -ForegroundColor Green
Write-Host "Pasta do projeto: $($paths.ProjectDir)"
Write-Host "Tema definido: $($paths.TemaDefinido)"
Write-Host "Livro final: $($paths.LivroFinal)"
Write-Host "Videos narrados finais: $($paths.VideosNarradosFinal)"
Write-Host "Relatorio final: $($paths.RelatorioFinal)"
Write-Host ""

if ($AbrirPasta) { Invoke-Item -LiteralPath $paths.ProjectDir }

if (-not $ExecutarCodex) {
    Add-Status -StatusFile $paths.Status -Message "Estrutura criada. Execucao Codex nao solicitada."
    Write-Host "Nenhum agente foi executado. Use -ExecutarCodex com uma etapa ou com -Etapa tudo." -ForegroundColor Yellow
    return
}

if ($Etapa -eq "estrutura") {
    Add-Status -StatusFile $paths.Status -Message "Estrutura criada. Nenhuma etapa executada."
    Write-Host "Estrutura pronta. Nenhuma etapa foi executada porque -Etapa estrutura foi escolhida." -ForegroundColor Yellow
    return
}

if ($Etapa -in @("personagem", "tudo")) {
    Add-Status -StatusFile $paths.Status -Message "Iniciando etapa: personagem."
    Invoke-CodexAgent -Prompt (New-StagePrompt -Stage "personagem" -Topic $Tema -Paths $paths) -AgentPath $AgentRoot -ProjectPath $paths.ProjectDir -LogFile (Join-Path $paths.ProjectDir "logs\01_personagem_codex.log") -CodexExecutable $CodexPath
    Add-Status -StatusFile $paths.Status -Message "Etapa personagem concluida."
}

if ($Etapa -in @("pesquisa", "tudo")) {
    if (-not (Test-FileHasContent -Path $paths.PerfilPersonagem)) { throw "Rode primeiro: -Etapa personagem -ExecutarCodex" }
    if (-not (Test-FileHasContent -Path $paths.BibliaPersonagem)) { throw "Rode primeiro: -Etapa personagem -ExecutarCodex" }
    Add-Status -StatusFile $paths.Status -Message "Iniciando etapa: pesquisa."
    Invoke-CodexAgent -Prompt (New-StagePrompt -Stage "pesquisa" -Topic $Tema -Paths $paths) -AgentPath $AgentRoot -ProjectPath $paths.ProjectDir -LogFile (Join-Path $paths.ProjectDir "logs\02_pesquisa_codex.log") -CodexExecutable $CodexPath
    Add-Status -StatusFile $paths.Status -Message "Etapa pesquisa concluida."
}

if ($Etapa -in @("livro", "tudo")) {
    if (-not (Test-FileHasContent -Path $paths.PerfilPersonagem)) { throw "Rode primeiro: -Etapa personagem -ExecutarCodex" }
    if (-not (Test-FileHasContent -Path $paths.BibliaPersonagem)) { throw "Rode primeiro: -Etapa personagem -ExecutarCodex" }
    if (-not (Test-FileHasContent -Path $paths.PesquisaHistoria)) { throw "Rode primeiro: -Etapa pesquisa -ExecutarCodex" }
    Add-Status -StatusFile $paths.Status -Message "Iniciando etapa: livro."
    Invoke-CodexAgent -Prompt (New-StagePrompt -Stage "livro" -Topic $Tema -Paths $paths) -AgentPath $AgentRoot -ProjectPath $paths.ProjectDir -LogFile (Join-Path $paths.ProjectDir "logs\03_livro_codex.log") -CodexExecutable $CodexPath
    Add-Status -StatusFile $paths.Status -Message "Etapa livro concluida."
}

if ($Etapa -in @("social", "tudo")) {
    if (-not (Test-FileHasContent -Path $paths.LivroRascunho)) { throw "Rode primeiro: -Etapa livro -ExecutarCodex" }
    if (-not (Test-FileHasContent -Path $paths.PoemasMelancolicos)) { throw "Rode primeiro: -Etapa livro -ExecutarCodex" }
    Add-Status -StatusFile $paths.Status -Message "Iniciando etapa: social."
    Invoke-CodexAgent -Prompt (New-StagePrompt -Stage "social" -Topic $Tema -Paths $paths) -AgentPath $AgentRoot -ProjectPath $paths.ProjectDir -LogFile (Join-Path $paths.ProjectDir "logs\04_social_codex.log") -CodexExecutable $CodexPath
    Add-Status -StatusFile $paths.Status -Message "Etapa social concluida."
}

if ($Etapa -in @("videos", "tudo")) {
    if (-not (Test-FileHasContent -Path $paths.LivroRascunho)) { throw "Rode primeiro: -Etapa livro -ExecutarCodex" }
    if (-not (Test-FileHasContent -Path $paths.PoemasMelancolicos)) { throw "Rode primeiro: -Etapa livro -ExecutarCodex" }
    if (-not (Test-FileHasContent -Path $paths.PlanoPublicacoes)) { throw "Rode primeiro: -Etapa social -ExecutarCodex" }
    Add-Status -StatusFile $paths.Status -Message "Iniciando etapa: videos narrados."
    Invoke-CodexAgent -Prompt (New-StagePrompt -Stage "videos" -Topic $Tema -Paths $paths) -AgentPath $AgentRoot -ProjectPath $paths.ProjectDir -LogFile (Join-Path $paths.ProjectDir "logs\05_videos_codex.log") -CodexExecutable $CodexPath
    Add-Status -StatusFile $paths.Status -Message "Etapa videos narrados concluida."
}

if ($Etapa -in @("imagens", "tudo")) {
    if (-not (Test-FileHasContent -Path $paths.LivroRascunho)) { throw "Rode primeiro: -Etapa livro -ExecutarCodex" }
    if (-not (Test-FileHasContent -Path $paths.PlanoPublicacoes)) { throw "Rode primeiro: -Etapa social -ExecutarCodex" }
    if (-not (Test-FileHasContent -Path $paths.ConteudosCurtos)) { throw "Rode primeiro: -Etapa social -ExecutarCodex" }
    if (-not (Test-FileHasContent -Path $paths.PlanoVideosNarrados)) { throw "Rode primeiro: -Etapa videos -ExecutarCodex" }
    if (-not (Test-FileHasContent -Path $paths.TextosVideosNarrados)) { throw "Rode primeiro: -Etapa videos -ExecutarCodex" }
    Add-Status -StatusFile $paths.Status -Message "Iniciando etapa: imagens."
    Invoke-CodexAgent -Prompt (New-StagePrompt -Stage "imagens" -Topic $Tema -Paths $paths) -AgentPath $AgentRoot -ProjectPath $paths.ProjectDir -LogFile (Join-Path $paths.ProjectDir "logs\06_imagens_codex.log") -CodexExecutable $CodexPath
    Add-Status -StatusFile $paths.Status -Message "Etapa imagens concluida."
}

if ($Etapa -in @("capa", "tudo")) {
    if (-not (Test-FileHasContent -Path $paths.GuiaVisual)) { throw "Rode primeiro: -Etapa imagens -ExecutarCodex" }
    if (-not (Test-FileHasContent -Path $paths.PromptsCenas)) { throw "Rode primeiro: -Etapa imagens -ExecutarCodex" }
    if (-not (Test-FileHasContent -Path $paths.LivroRascunho)) { throw "Rode primeiro: -Etapa livro -ExecutarCodex" }
    Add-Status -StatusFile $paths.Status -Message "Iniciando etapa: capa."
    Invoke-CodexAgent -Prompt (New-StagePrompt -Stage "capa" -Topic $Tema -Paths $paths) -AgentPath $AgentRoot -ProjectPath $paths.ProjectDir -LogFile (Join-Path $paths.ProjectDir "logs\07_capa_codex.log") -CodexExecutable $CodexPath
    Add-Status -StatusFile $paths.Status -Message "Etapa capa concluida."
}

if ($Etapa -in @("final", "tudo")) {
    foreach ($required in @($paths.PerfilPersonagem, $paths.BibliaPersonagem, $paths.PesquisaHistoria, $paths.OutlineLivro, $paths.LivroRascunho, $paths.PoemasMelancolicos, $paths.PlanoPublicacoes, $paths.ConteudosCurtos, $paths.LegendasDescricoes, $paths.PlanoVideosNarrados, $paths.TextosVideosNarrados, $paths.GuiaVisual, $paths.PromptsCenas, $paths.PromptCapa)) {
        if (-not (Test-FileHasContent -Path $required)) { throw "Etapas anteriores ainda nao geraram todos os arquivos obrigatorios. Rode o fluxo completo ou conclua personagem, pesquisa, livro, social, imagens e capa." }
    }
    Add-Status -StatusFile $paths.Status -Message "Iniciando etapa: final."
    Invoke-CodexAgent -Prompt (New-StagePrompt -Stage "final" -Topic $Tema -Paths $paths) -AgentPath $AgentRoot -ProjectPath $paths.ProjectDir -LogFile (Join-Path $paths.ProjectDir "logs\08_final_codex.log") -CodexExecutable $CodexPath
    Add-Status -StatusFile $paths.Status -Message "Etapa final concluida."
}

Add-Status -StatusFile $paths.Status -Message "Pipeline solicitado finalizado."
Write-Host ""
Write-Host "Pipeline finalizado." -ForegroundColor Green
