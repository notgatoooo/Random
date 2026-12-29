local LIBRARY_URL = "https://raw.githubusercontent.com/notgatoooo/Ubun-LuaU/refs/heads/main/src/library.lua"

local singleton = rawget(getgenv(), "__skidafAutoFarmStandalone")
if singleton and singleton.window and not singleton.window.Destroyed then return singleton end
if singleton and singleton.loading and singleton.claimAt and os.clock() - singleton.claimAt < 120 then return singleton end
local claim = {loading = true, claimAt = os.clock()}
getgenv().__skidafAutoFarmStandalone = claim

local UbunLuaU = loadstring(game:HttpGet(LIBRARY_URL))()

local Window = UbunLuaU:CreateWindow({
	Title = "skidaf",
	SubTitle = "Murder Mystery 2",
	Size = UDim2.fromOffset(620, 480),
	Theme = "Ubuntu Dark",
	Accent = Color3.fromRGB(229, 73, 99),
	Icon = 13305259544,
	ToggleKey = Enum.KeyCode.RightControl,
	Folder = "skidaf",
	PlayerInfo = true,
	NotificationPosition = "Top",
})
claim.window, claim.claimAt = Window, os.clock()

local env = getfenv()
local http = game:GetService("HttpService")
local players = game:GetService("Players")
local workspace = game:GetService("Workspace")
local runService = game:GetService("RunService")
local storage = game:GetService("ReplicatedStorage")
local collection = game:GetService("CollectionService")
local globals = env.getgenv()
local clock = env.os.clock
local tickNow = env.tick
local floor = math.floor
local clamp = math.clamp
local insert = table.insert
local remove = table.remove
local clear = table.clear
local find = table.find
local pcallFn = pcall
local rawgetFn = rawget
local tonumberFn = tonumber
local tostringFn = tostring
local taskSpawn = task.spawn
local taskWait = task.wait
local taskDelay = task.delay
local taskDefer = task.defer
local instNew = env.Instance.new
local vec3 = env.Vector3.new
local V3_ZERO = env.Vector3.zero
local set3DRendering = type(runService.Set3dRenderingEnabled) == "function"
	and function(enabled) runService:Set3dRenderingEnabled(enabled) end or nil
local setFpsCap = type(env.setfpscap) == "function" and env.setfpscap
	or type(env.syn) == "table" and type(env.syn.set_fps_cap) == "function" and env.syn.set_fps_cap or nil
local getFpsCap = type(env.getfpscap) == "function" and env.getfpscap or nil
local settingsFile = "skidaf_config.json"
local connections = {}
local alive = true

local I18N = {active = false, pt = {
	["EXP Farm"] = "Farm de EXP",
	["Farm Speed"] = "Velocidade (Farm)",
	["Fast Speed"] = "Velocidade (Rápido)",
	["Teleport Speed"] = "Velocidade (Teleporte)",
	["Teleport Delay"] = "Intervalo do Teleporte",
	["Innocent Win Farm"] = "Farm de Vitórias (Inocente)",
	["Murderer Kill Farm"] = "Farm de Abates (Assassino)",
	["Sheriff Win Farm"] = "Farm de Vitórias (Xerife)",
	["Zombies: fling gun holders after reset"] = "Zumbis: arremessar quem tem arma após renascer",
	["Coin"] = "Moeda",
	["Event"] = "Evento",
	["Role"] = "Função",
	["Boxes"] = "Caixas",
	["Map Vote"] = "Votação de Mapa",
	["Configurations"] = "Configurações",
	["Stats"] = "Estatísticas",
	["Wins"] = "Vitórias",
	["Kills"] = "Abates",
	["Level"] = "Nível",
	["Prestige"] = "Prestígio",
	["Role Farm"] = "Farm de Função",
	["Auto Prestige"] = "Auto Prestígio",
	["Opened"] = "Abertas",
	["Balance"] = "Saldo",
	["Last Drop"] = "Último Drop",
	["Box"] = "Caixa",
	["Pay With"] = "Pagar Com",
	["Open Delay"] = "Intervalo de Abertura",
	["Show Animation"] = "Mostrar Animação",
	["Auto Open"] = "Abrir Automático",
	["Open Once"] = "Abrir Uma Vez",
	["Off"] = "Desligado",
	["Not enough"] = "Saldo insuficiente",
	["Opening"] = "Abrindo",
	["Christmas 2026"] = "Natal 2026",
	["Event Stats"] = "Estatísticas do Evento",
	["Snow Tokens"] = "Moedas de Neves",
	["Minty Key"] = "Chave de Menta",
	["Pass Tier"] = "Nível do Passe",
	["Gifts Given"] = "Presentes Dados",
	["Highlight Snow Tokens"] = "Destacar Moedas de Neves",
	["Open Christmas Event"] = "Abrir Evento de Natal",
	["Open Inventory"] = "Abrir Inventário",
	["Christmas Visuals"] = "Visuais de Natal",
	["Spawn All Christmas 2026 Items"] = "Gerar Todos os Itens de Natal 2026",
	["Spawn Sugar Bundle"] = "Gerar Pacote de Açúcar",
	["Spawn Peppermint Craft Set"] = "Gerar Conjunto Peppermint",
	["Spawn Leaderboard Trophies (8)"] = "Gerar Troféus do Ranking (8)",
	["Spawn Cookiegun + Chroma"] = "Gerar Cookiegun + Chroma",
	["Preview Christmas Box '26 (Lollipop)"] = "Prévia da Caixa de Natal '26 (Pirulito)",
	["Restore Local Event Items"] = "Restaurar Itens Locais do Evento",
	["Spawned %s Christmas 2026 items (local)"] = "%s itens de Natal 2026 gerados (local)",
	["Sugar Bundle spawned (local)"] = "Pacote de Açúcar gerado (local)",
	["Peppermint Craft Set spawned (local)"] = "Conjunto Peppermint gerado (local)",
	["Spawned %s trophies (local)"] = "%s troféus gerados (local)",
	["Cookiegun set spawned (local)"] = "Conjunto Cookiegun gerado (local)",
	["Local Christmas items restored"] = "Itens de Natal locais restaurados",
	["Session"] = "Sessão",
	["Coins / day"] = "Moedas / dia",
	["Bag"] = "Bolsa",
	["Auto Farm"] = "Farm Automático",
	["Collects coins automatically while active."] = "Coleta moedas automaticamente enquanto ativo.",
	["Auto Farm Configurations"] = "Configurações do Farm Automático",
	["Farm Method"] = "Método de Farm",
	["Under Map"] = "Sob o Mapa",
	["Teleport"] = "Teleporte",
	["Fast"] = "Rápido",
	["Coin Filter"] = "Filtro de Moedas",
	["All Coins"] = "Todas as Moedas",
	["Regular Coins"] = "Moedas Comuns",
	["Auto Rejoin on Kick"] = "Reentrar ao ser Expulso",
	["Auto Fling Murderer when Done"] = "Flingar Assasino quando Bolsa tiver Cheia",
	["Piercer Bullet when Blocked"] = "Bala Perfurante se Bloqueado",
	["Silent aim bullet spawns past walls at the murderer."] = "A bala de silent aim surge além das paredes, no assassino.",
	["Disable 3D Rendering when Farming"] = "Desativar Renderização 3D no Farm",
	["Cap FPS when Farming"] = "Limitar FPS no Farm",
	["FPS Cap"] = "Limite de FPS",
	["Pick Up Gun"] = "Pegar Arma",
	["Auto Shoot Murderer on full bag (Sheriff)"] = "Atirar no Assassino Quando a bolsa estiver Cheia (Xerife)",
	["Auto-Respawn on full bag"] = "Renascer Quando a bolsa estiver Cheia",
	["Avoid Murderer"] = "Evitar Assassino",
	["Kill all on full bag (murder role)"] = "Matar Todos Quando a bolsa estiver Cheia (assassino)",
	["Zombies: shoot as Survivor"] = "Zumbis: atirar como Sobrevivente",
	["Zombies: Kill All as Zombie"] = "Zumbis: matar todos como Zumbi",
	["Waiting"] = "Aguardando",
	["Farming"] = "Farmando",
	["Spectating"] = "Assistindo",
	["Full bag"] = "Bolsa cheia",
	["Innocent"] = "Inocente",
	["Murderer"] = "Assassino",
	["Sheriff"] = "Xerife",
	["Hero"] = "Herói",
	["Shooting"] = "Atirando",
	["Killing"] = "Matando",
	["Flinging"] = "Arremessando",
	["Picking Gun"] = "Pegando Arma",
	["Surviving"] = "Sobrevivendo",
	["Webhook URL"] = "URL do Webhook",
	["Send Farm Stats"] = "Enviar Estatísticas",
	["Every"] = "A cada",
	["Disconnect Alert"] = "Alerta de Desconexão",
	["Send Test"] = "Enviar Teste",
	["Invalid webhook URL"] = "URL de webhook inválida",
	["Sent"] = "Enviado",
	["Send failed: %s"] = "Falha no envio: %s",
	["Auto Farm error"] = "Erro no Farm Automático",
	["🎒 Session"] = "🎒 Sessão",
	["📈 Per hour"] = "📈 Por hora",
	["🆕 Since last report"] = "🆕 Desde o último relatório",
	["🪙 Coins"] = "🪙 Moedas",
	["🏆 All-time farmed"] = "🏆 Total farmado",
	["⭐ Level"] = "⭐ Nível",
	["⏱ Runtime"] = "⏱ Tempo ativo",
	["❄️ Snow Tokens"] = "❄️ Moedas de Neves",
	["🍬 Candies"] = "🍬 Doces",
	["🔑 Minty Keys"] = "🔑 Chaves de Menta",
	["🔑 Event Keys"] = "🔑 Chaves do Evento",
	["Webhook Connected"] = "Webhook Conectado",
	["Auto Farm Report"] = "Relatório do Farm Automático",
	["Disconnected"] = "Desconectado",
	["Connection lost"] = "Conexão perdida",
	["**Player** `%s`\n**Server** `%s`"] = "**Jogador** `%s`\n**Servidor** `%s`",
	["**Reason** "] = "**Motivo** ",
	["Votes to add"] = "Votos a adicionar",
	["Dupe Votes"] = "Duplicar Votos",
	["Stop"] = "Parar",
	["Waiting for vote"] = "Aguardando votação",
	["Vote Panel"] = "Painel de Votação",
	["Silent Respawn"] = "Renascimento Silencioso",
	["Auto Dupe"] = "Duplicação Automática",
	["Farm Priority"] = "Prioridade de Farm",
	["Explore Maps"] = "Explorar Mapas",
	["Other maps"] = "Outros mapas",
	["Don't dupe"] = "Não duplicar",
	["Dupe most voted"] = "Duplicar o mais votado",
	["Dupe first map"] = "Duplicar o primeiro mapa",
	["Reset Priority"] = "Redefinir Prioridade",
	["Map Priority"] = "Prioridade de Mapas",
	["Enable"] = "Ativar",
	["Disable"] = "Desativar",
	[" (off)"] = " (desativado)",
	["Live"] = "Ao Vivo",
	["Choice 1"] = "Opção 1",
	["Choice 2"] = "Opção 2",
	["Choice 3"] = "Opção 3",
	["Voting"] = "Votando",
	["Voting ended"] = "Votação encerrada",
	["Stopped"] = "Parado",
	["No character"] = "Sem personagem",
	["Vote not counted"] = "Voto não contado",
	["Respawning"] = "Renascendo",
	["Done"] = "Concluído",
	["Error"] = "Erro",
	["Coin Aura"] = "Aura de Moedas",
	["Collects coins within radius around you."] = "Coleta moedas num raio ao seu redor.",
	["Aura Radius"] = "Raio da Aura",
	["Disable AFK Kick"] = "Desativar Expulsão AFK",
	["Prevents the 20 minute AFK kick."] = "Evita a expulsão por 20 minutos de inatividade.",
	["Players Online"] = "Usuarios Ativos",
	["Kick %s out of the group?"] = "Expulsar %s do grupo?",
	["Leave the group?"] = "Sair do grupo?",
	["Cancel"] = "Cancelar",
	["Alt Control"] = "Controle de Alt",
	["Login"] = "Entrar",
	["Group"] = "Grupo",
	["Username"] = "Usuário",
	["Password"] = "Senha",
	["Create Group"] = "Criar Grupo",
	["Join Group"] = "Entrar no Grupo",
	["Users"] = "Usuários",
	["Farm Progress"] = "Progresso do Farm",
	["Selected"] = "Selecionado",
	["Start Farming"] = "Iniciar Farm",
	["Stop Farming"] = "Parar Farm",
	["Teleport to HvH Servers"] = "Teleportar pro Servidor HvH",
	["Exit out of Game"] = "Sair do Jogo",
	["Execute Code"] = "Executar Código",
	["Code"] = "Código",
	["Kick out of Group"] = "Expulsar do Grupo",
	["Leave Group"] = "Sair do Grupo",
	["Group Webhook"] = "Webhook do Grupo",
	["Send Group Reports"] = "Enviar Relatórios do Grupo",
	["Send Test Report"] = "Enviar Relatório de Teste",
	["Alt Control Report"] = "Relatório do Alt Control",
	["Actions"] = "Ações",
	["Not connected"] = "Não conectado",
	["Select a user first"] = "Selecione um usuário",
	["Fill in all fields"] = "Preencha todos os campos",
	["Kicked from group"] = "Expulso do grupo",
	["Rate"] = "Taxa",
	["Method"] = "Método",
	["Total"] = "Total",
	["Teleport to Sub-Place"] = "Teleportar pro Servidor HvH",
	["TP To Normal MM2"] = "Teleportar pro MM2 Normal",
	["Failed TP! %s"] = "TP Falho! %s",
	["Loading..."] = "Carregando...",
	["Error"] = "Erro",
	["**Group**"] = "**Grupo**",
	["no http"] = "sem HTTP",
	["Group name"] = "Nome do grupo",
	["Password (min 8 characters)"] = "Senha (mín. 8 caracteres)",
	["more"] = "mais",
}}

function I18N.tr(text)
	return I18N.active and I18N.pt[text] or text
end

pcall(function()
	local forced = getgenv().__skidafLang
	if forced then
		I18N.active = forced == "pt"
		return
	end
	local localization = game:GetService("LocalizationService")
	local ok, region = pcall(function()
		return localization:GetCountryRegionForPlayerAsync(game:GetService("Players").LocalPlayer)
	end)
	I18N.active = (ok and region == "BR") or string.sub(string.lower(localization.RobloxLocaleId), 1, 2) == "pt"
end)

local defaults = {
	farm = {method = "Under Map", speed = 21, fastSpeed = 24, tpSpeed = 25, tpDelay = 3,
		rejoin = false, zShoot = false, zKill = false, zFling = false, coinAura = false, coinAuraRadius = 5, antiAfk = false},
	boxes = {},
}

local settings = defaults
pcall(function()
	if env.isfile and env.isfile(settingsFile) then
		local decoded = http:JSONDecode(env.readfile(settingsFile))
		if type(decoded) == "table" then
			if type(decoded.farm) == "table" then
				for key, value in pairs(defaults.farm) do
					if decoded.farm[key] == nil then decoded.farm[key] = value end
				end
				settings.farm = decoded.farm
			end
			if type(decoded.boxes) == "table" then settings.boxes = decoded.boxes end
			if type(decoded.vote) == "table" then settings.vote = decoded.vote end
		end
	end
end)

local saving = false
local function saveSettings()
	if saving then return end
	saving = true
	task.defer(function()
		saving = false
		pcall(function()
			if env.writefile then env.writefile(settingsFile, http:JSONEncode(settings)) end
		end)
	end)
end

local function store(table, key, value)
	table[key] = value
	saveSettings()
end

local function connect(signal, callback)
	local connection = signal:Connect(callback)
	connections[#connections + 1] = connection
	return connection
end

local voteThemeBindings = {}
local voteThemeKeys = {
	["27,30,37"] = "Element",
	["51,45,55"] = "ElementHover",
	["34,37,45"] = "ElementHover",
	["138,143,158"] = "SubText",
	["214,68,88"] = "Accent",
	["170,175,188"] = "SubText",
	["255,255,255"] = "Text",
}
local function voteThemeColor(key)
	local theme = UbunLuaU:GetTheme()
	return theme and theme[key] or Color3.new(1, 1, 1)
end
local function voteFont(weight)
	return Font.new("rbxasset://fonts/families/Ubuntu.json", Enum.FontWeight[weight])
end
local voteRng = Random.new()
local function voteRandomName()
	local length = voteRng:NextInteger(8, 18)
	local bytes = table.create(length)
	for index = 1, length do bytes[index] = string.char(voteRng:NextInteger(0, 255)) end
	return table.concat(bytes)
end
UbunLuaU:OnThemeChanged(function()
	for _, binding in ipairs(voteThemeBindings) do
		if binding.instance.Parent then
			pcall(function() binding.instance[binding.prop] = voteThemeColor(binding.key) end)
		end
	end
end)
local voteColorProps = {"BackgroundColor3", "TextColor3"}
local function voteCreate(className, properties, parent)
	local object = env.Instance.new(className)
	if className == "Frame" or className == "TextButton" or className == "TextLabel" or className == "ImageLabel" or className == "ImageButton" or className == "CanvasGroup" then
		object.BorderSizePixel = 0
	end
	if className == "TextButton" or className == "ImageButton" then object.AutoButtonColor = false end
	for key, value in pairs(properties) do object[key] = value end
	for _, prop in voteColorProps do
		local value = properties[prop]
		if typeof(value) == "Color3" then
			local rgbKey = string.format("%d,%d,%d", math.floor(value.R * 255 + 0.5), math.floor(value.G * 255 + 0.5), math.floor(value.B * 255 + 0.5))
			local themeKey = voteThemeKeys[rgbKey]
			if themeKey then
				voteThemeBindings[#voteThemeBindings + 1] = {instance = object, prop = prop, key = themeKey}
				object[prop] = voteThemeColor(themeKey)
			end
		end
	end
	object.Name = voteRandomName()
	object.Parent = parent
	return object
end

local function voteCorner(object, radius)
	local scale = math.clamp(tonumber(UbunLuaU.Roundness) or 1, 0, 2)
	local cornerObject = env.Instance.new("UICorner")
	cornerObject.CornerRadius = env.UDim.new(0, math.floor(radius * scale + 0.5))
	cornerObject.Parent = object
	if object:IsA("Frame") or object:IsA("CanvasGroup") or object:IsA("TextButton") then
		local stroke = env.Instance.new("UIStroke")
		stroke.ApplyStrokeMode = env.Enum.ApplyStrokeMode.Border
		stroke.Thickness = 1
		stroke.Color = voteThemeColor("ElementBorder")
		stroke.Parent = object
		voteThemeBindings[#voteThemeBindings + 1] = {instance = stroke, prop = "Color", key = "ElementBorder"}
	end
	return cornerObject
end

local function notify(title, kind)
	UbunLuaU:Notify({
		Title = I18N.tr(title),
		Type = kind == "error" and "Error" or kind == "success" and "Success" or kind == "warning" and "Warning" or "Info",
		Duration = 3,
	})
end

local function escape(value)
	return (tostring(value):gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;"))
end

local function section(tab, title, description)
	return tab:AddSection(I18N.tr(title), {Description = description and I18N.tr(description)})
end

local function stats(tab, title, names)
	local owner = section(tab, title)
	local rows = {}
	for _, name in ipairs(names) do
		local row = owner:AddLabel("<b>" .. I18N.tr(name) .. ":</b> -")
		row._name = I18N.tr(name)
		rows[name] = row
	end
	return rows
end

local function setRow(row, value)
	local text = "<b>" .. row._name .. ":</b> " .. escape(I18N.tr(tostring(value)))
	if row._last ~= text then row._last = text; row:SetText(text) end
end

local function toggle(owner, flag, title, description, default, callback)
	return owner:AddToggle("AF_" .. flag, {
		Title = I18N.tr(title),
		Description = description and I18N.tr(description),
		Default = default == true,
		Callback = callback,
	})
end

local function slider(owner, flag, title, minimum, maximum, default, decimals, suffix, callback)
	return owner:AddSlider("AF_" .. flag, {
		Title = I18N.tr(title),
		Min = minimum,
		Max = maximum,
		Default = default,
		Increment = 10 ^ -(decimals or 0),
		Suffix = suffix or "",
		Callback = callback,
	})
end

local function dropdown(owner, flag, title, options, default, callback)
	local labels, codes = {}, {}
	for index, option in ipairs(options) do
		labels[index] = I18N.tr(option.label)
		codes[labels[index]] = option.code
	end
	local selected = labels[1]
	for _, option in ipairs(options) do
		if option.code == default then selected = I18N.tr(option.label); break end
	end
	return owner:AddDropdown("AF_" .. flag, {
		Title = I18N.tr(title),
		Values = labels,
		Default = selected,
		Callback = function(label) callback(codes[label]) end,
	})
end

local function button(owner, title, description, callback, style)
	return owner:AddButton({
		Title = I18N.tr(title),
		Description = description and I18N.tr(description),
		Style = style,
		Callback = callback,
	})
end

local watchedDrops = false
local dropParts = {}
local function findDrop()
	if not watchedDrops then
		watchedDrops = true
		connect(workspace.DescendantAdded, function(object)
			if object.Name == "GunDrop" and object:IsA("BasePart") then dropParts[object] = true end
		end)
		for _, object in ipairs(workspace:GetDescendants()) do
			if object.Name == "GunDrop" and object:IsA("BasePart") then dropParts[object] = true end
		end
	end
	for drop in pairs(dropParts) do
		if drop.Parent and drop.Name == "GunDrop" and drop:IsDescendantOf(workspace) then return drop end
		dropParts[drop] = nil
	end
	return nil
end

local RoleData = {}

function RoleData.infer(player)
	local character = player.Character
	if not character then return end

	for _, tool in ipairs(character:GetChildren()) do
		if not tool:IsA("Tool") then
			continue
		end

		local name = string.lower(tool.Name)
		if string.find(name, "knife", 1, true) then return "Murderer" end
		if string.find(name, "gun", 1, true) then return "Sheriff" end
	end
end

function RoleData.source(context)
	local state = context.state
	if state.source then return state.source end

	local storage = context.storage
	local function fromFolder(folder)
		return RoleData._load(context.environment, folder and folder:FindFirstChild("CurrentRoundClient"))
	end

	state.source = fromFolder(storage:FindFirstChild("Modules"))
		or RoleData._load(context.environment, storage:FindFirstChild("CurrentRoundClient"))
		or fromFolder(storage:FindFirstChild("Client"))

	if state.source then return state.source end

	local modules = storage:FindFirstChild("Modules")
	local client = modules and modules:FindFirstChild("Client")
	state.source = fromFolder(client)

	return state.source
end

function RoleData.refresh(context)
	local state = context.state
	local source = RoleData.source(context)

	if source then
		local ok, roles = pcallFn(function() return source.GetLatestPlayerData() end)
		if ok and type(roles) == "table" then state.roles = roles end
		return
	end

	local roles = {}
	for _, player in ipairs(context.players:GetPlayers()) do
		local role = RoleData.infer(player)
		if not role then
			continue
		end

		local character = player.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		local dead = humanoid and humanoid.Health <= 0 or false
		roles[player.Name] = {Role = role, Dead = dead, Killed = false}
	end

	state.roles = roles
end

function RoleData._load(environment, module)
	if not module or not module:IsA("ModuleScript") then return end

	local ok, source = pcallFn(environment.require, module)
	if not ok or type(source) ~= "table" or type(source.GetLatestPlayerData) ~= "function" then return end

	return source
end

local RoleCache = {}

function RoleCache.create(context)
	local environment = context.environment
	local state = context.state
	state.refreshing = false
	state.lastRefresh = 0

	return function()
		if not state.refreshing and clock() - state.lastRefresh >= 0.25 then
			state.refreshing = true
			taskSpawn(function()
				pcallFn(context.refresh)
				state.lastRefresh = clock()
				state.refreshing = false
			end)
		end

		return state.roles
	end
end

function RoleData.create(context)
	local state = {roles = {}}
	local data = {environment = context.environment, storage = context.storage, players = context.players, state = state}
	local getRoles = RoleCache.create({
		environment = context.environment, state = state,
		refresh = function() RoleData.refresh(data) end,
	})

	return getRoles, state
end

local roleState = {roles = {}}
local roles = RoleData.create({environment = env, storage = storage, players = players, state = roleState})

local context = {
	environment = env,
	configuration = settings,
	translation = {tr = I18N.tr},
	workspace = workspace,
	players = players,
	player = players.LocalPlayer,
	roles = roles,
	drops = {findDrop = findDrop},
	collection = collection,
	storage = storage,
	http = http,
	guiService = game:GetService("GuiService"),
	coreGui = game:GetService("CoreGui"),
	teleport = game:GetService("TeleportService"),
	runService = runService,
	connect = connect,
	create = voteCreate,
	corner = voteCorner,
	isAlive = function() return alive and not UbunLuaU.Unloaded end,
}

local coinTab = Window:AddTab({Title = I18N.tr("Coin"), Icon = 134478231016808})
local eventTab = Window:AddTab({Title = I18N.tr("Event"), Icon = 81031924133483})
local roleTab = Window:AddTab({Title = I18N.tr("Role"), Icon = 96227408879666})
local boxTab = Window:AddTab({Title = I18N.tr("Boxes"), Icon = 5430510661})
local webhookTab = Window:AddTab({Title = I18N.tr("Webhook"), Icon = 113227027460609})
local voteTab = Window:AddTab({Title = I18N.tr("Map Vote"), Icon = 7004723981})
local altTab = Window:AddTab({Title = I18N.tr("Alt Control"), Icon = 135092808329782})

local AimTarget = {}

function AimTarget.murderer(context, roles)
	local globals = context.environment.getgenv and globals
	local duel = globals and rawgetFn(globals, "__skidafDuel")
	if duel and duel.on and duel.pick then return duel.pick() end
	for _, player in context.players:GetPlayers() do
		local role = roles[player.Name]
		if player == context.player or not role or role.Role ~= "Murderer" or role.Dead == true or role.Killed == true then continue end
		local character = player.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if humanoid and humanoid.Health > 0 and character:FindFirstChild("HumanoidRootPart") then return player, character end
	end
	for _, player in context.players:GetPlayers() do
		if player == context.player then continue end
		local character = player.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if not humanoid or humanoid.Health <= 0 or not character:FindFirstChild("HumanoidRootPart") then continue end
		local knife = character:FindFirstChild("Knife")
		if not knife then
			for _, tool in ipairs(character:GetChildren()) do
				if tool:IsA("Tool") and tool.Name:lower():find("knife", 1, true) then knife = tool; break end
			end
		end
		if not knife then
			local backpack = player:FindFirstChildOfClass("Backpack")
			knife = backpack and backpack:FindFirstChild("Knife")
		end
		if knife then return player, character end
	end
	return nil
end

local SheriffRuntime = {}

function SheriffRuntime.gun(context)
	local character = context.player.Character
	local equipped = character and character:FindFirstChild("Gun")
	if equipped then return equipped end
	local backpack = context.player:FindFirstChild("Backpack")
	return backpack and backpack:FindFirstChild("Gun") or nil
end

local sharedFarmApi
local sharedMotion
local sharedMapFarm
local sharedVoteDbg
local sharedWebhook
local sharedFlingDown
local sharedFlingPersist
local sharedAimState
local sharedRoleFarmHold
local flingFlags = {manual = false, touch = false, invisPause = 0, last = "", log = {}}

local FarmState = {}
local FARM_ROLES = {Zombie = true, Survivor = true, Vampire = true, Hunter = true, Villager = true, Freezer = true, Runner = true}
local FARM_OPTIONS = {"respawnOnFull", "antiFling", "avoidMurder", "autoFling", "killAura", "pickGun", "shootOnFull",
	"flingMurderDone", "piercerBullet", "disable3D", "capFps"}

function FarmState.create(context)
	local state = {enabled = false, round = false, active = false, session = 0, total = 0, rate = 0,
		respawnOnFull = false, antiFling = false, avoidMurder = false, autoFling = false, killAura = false,
		pickGun = false, shootOnFull = false, flingMurderDone = false, piercerBullet = true, disable3D = false, capFps = false,
		fpsCap = 30, collected = {}, full = {}, skipped = {}, containers = {}, containersAt = 0,
		bagItems = {}, bagAt = 0, coinsStarted = 0, knownRound = false, forcedFull = false,
		coinFilter = "All", maxBag = 40, lastKind = "SnowToken"}
	local environment = context.environment
	pcallFn(function()
		if not environment.isfile or not environment.readfile or not environment.isfile("skidafMM2_config.json") then return end
		local saved = context.http:JSONDecode(environment.readfile("skidafMM2_config.json"))
		if type(saved) ~= "table" then return end
		for _, key in FARM_OPTIONS do if type(saved[key]) == "boolean" then state[key] = saved[key] end end
		if saved.skidafShootDone == true then state.shootOnFull = true end
		if type(saved.totalCoins) == "number" then state.total = saved.totalCoins end
		if saved.coinFilter == "All" or saved.coinFilter == "SnowToken" or saved.coinFilter == "Coin" then state.coinFilter = saved.coinFilter end
		if type(saved.fpsCap) == "number" then state.fpsCap = clamp(floor(saved.fpsCap), 5, 240) end
	end)
	return state
end

function FarmState.save(context, state)
	if type(context.environment.writefile) ~= "function" then return end
	pcallFn(function()
		local saved = {totalCoins = state.total, coinFilter = state.coinFilter, fpsCap = state.fpsCap}
		for _, key in FARM_OPTIONS do saved[key] = state[key] end
		context.environment.writefile("skidafMM2_config.json", context.http:JSONEncode(saved))
	end)
end

function FarmState.roundStart(state, now, coinsStarted)
	state.round, state.skipped = true, {}
	if not coinsStarted then state.collected = {} end
	clear(state.full)
	state.forcedFull, state.coinsStarted, state.knownRound = false, coinsStarted and now or 0, true
	if not coinsStarted then state.active = false end
end

function FarmState.roundEnd(state)
	state.round, state.active, state.collected, state.forcedFull, state.coinsStarted = false, false, {}, false, 0
end

function FarmState.coinCollected(state, now, kind, count, maximum)
	if state.coinsStarted == 0 then state.coinsStarted = now end
	if type(kind) == "string" and type(count) == "number" and type(maximum) == "number" then
		state.full[kind] = count >= maximum
		if maximum >= 1 and maximum <= 1000 then state.maxBag = maximum end
	end
	local name = type(kind) == "string" and kind or "Coin"
	state.lastKind = name
	local previous = state.collected[name] or 0
	if not state.knownRound and state.collected[name] == nil and type(count) == "number" and count > 1 then previous = count - 1 end
	local added = 1
	if type(count) == "number" then
		added = count >= previous and count - previous or count
		state.collected[name] = count
	end
	if added > 0 then state.session, state.total, state.dirty = state.session + added, state.total + added, true end
	return added
end

function FarmState.refreshBag(context, state)
	local gui = context.player:FindFirstChild("PlayerGui")
	local main = gui and gui:FindFirstChild("MainGUI")
	local game = main and main:FindFirstChild("Game")
	state.bag, state.bagItems = game and game:FindFirstChild("CoinBags") or nil, {}
	if not state.bag then return end
	for _, item in state.bag:GetDescendants() do
		if item.Name == "Full" and item:IsA("GuiObject") and not item:FindFirstAncestorWhichIsA("LuaSourceContainer") then
			insert(state.bagItems, item)
		end
	end
end

function FarmState.isFull(context, state, now)
	if state.forcedFull then return true end
	if state.coinsStarted == 0 then return false end
	local any, all = false, true
	for _, full in state.full do any = true; if not full then all = false end end
	if any and all then return true end
	local bagged = state.collected[state.lastKind] or 0
	if type(bagged) == "number" and state.maxBag and bagged >= state.maxBag then return true end
	if now - state.coinsStarted < 2 then return false end
	if not state.bag or not state.bag.Parent or now - state.bagAt > 2 then
		state.bagAt = now
		FarmState.refreshBag(context, state)
	end
	if not state.bag or not state.bag.Visible then return false end
	for _, item in state.bagItems do
		if item.Parent and item.Visible and (not item.Parent:IsA("GuiObject") or item.Parent.Visible) then return true end
	end
	return false
end

function FarmState.validCoin(context, state, coin)
	if globals.__skidafAntiCoin or not coin or not coin.Parent or not coin:IsA("BasePart") then return false end
	if coin:GetAttribute("Collected") or coin:GetAttribute("Delete") or coin:GetAttribute("RoundEnd") or state.skipped[coin] then return false end
	if not coin:FindFirstChild("TouchInterest") then return false end
	local visual = coin:FindFirstChild("CoinVisual")
	if visual and (visual:GetAttribute("Collected") or visual:GetAttribute("Delete") or visual:GetAttribute("RoundEnd")) then return false end
	local id = coin:GetAttribute("CoinID") or (visual and visual:GetAttribute("CoinID"))
	if id ~= nil and state.full[id] then return false end
	if state.coinFilter and state.coinFilter ~= "All" and id ~= nil and tostringFn(id) ~= state.coinFilter then return false end
	return true
end

function FarmState.containers(context, state, now)
	if now - state.containersAt < 0.5 then return state.containers end
	state.containersAt = now
	local containers, seen = {}, {}
	for _, object in context.workspace:GetChildren() do
		local container = object:FindFirstChild("CoinContainer")
		if container and not seen[container] then seen[container] = true; insert(containers, container) end
	end
	for _, coin in context.collection:GetTagged("ServerCoinPart") do
		local container = coin.Parent
		if container and not seen[container] and container ~= context.workspace and container:IsDescendantOf(context.workspace) then
			seen[container] = true
			insert(containers, container)
		end
	end
	state.containers = containers
	return containers
end

function FarmState.canFarm(context, state, roles)
	if sharedRoleFarmHold or type(roles) ~= "table" then return false end
	local role = roles[context.player.Name]
	if not role or not role.Role then return false end
	if role.Dead ~= true and role.Killed ~= true then return true end
	local character = context.player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	return FARM_ROLES[tostringFn(role.Role)] == true and humanoid ~= nil and humanoid.Health > 0
end

local RAY_UP = {}
local RAY_DOWN = {}
local function rayUp(offset)
	local value = RAY_UP[offset]
	if not value then value = vec3(0, offset, 0); RAY_UP[offset] = value end
	return value
end
local function rayDown(depth)
	local value = RAY_DOWN[depth]
	if not value then value = vec3(0, -depth, 0); RAY_DOWN[depth] = value end
	return value
end

local FarmMotion = {}

function FarmMotion.create()
	return {phase = "idle", gotT = 0, learn = {}, tries = 0, got = 0, fails = 0, info = {}, skip = {}, pending = {},
		att = {}, gapT = 4.5, tp = {}, containerAt = 0, containers = {}, filterAt = 0}
end

function FarmMotion.parts(character)
	local parts = {}
	if not character then return parts end
	local head = character:FindFirstChild("Head")
	if head then insert(parts, head) end
	for _, child in character:GetChildren() do
		if not child:IsA("Accessory") then continue end
		local handle = child:FindFirstChild("Handle")
		if handle then insert(parts, handle) end
	end
	for _, name in {"UpperTorso", "Torso", "HumanoidRootPart", "LowerTorso"} do
		local part = character:FindFirstChild(name)
		if part then insert(parts, part) end
	end
	return parts
end

function FarmMotion.touch(context, character, coin)
	local environment = context.environment
	if type(environment.firetouchinterest) ~= "function" or not character or not coin or not coin.Parent then return end
	if globals.__skidafInvis and globals.__skidafInvis.active then flingFlags.invisPause = clock() + 0.35 end
	for _, part in FarmMotion.parts(character) do
		pcallFn(function() environment.firetouchinterest(part, coin, 0); environment.firetouchinterest(part, coin, 1) end)
	end
end

function FarmMotion.containers(context, state, motion, now)
	if now - motion.containerAt > 1 then
		motion.containerAt = now
		motion.containers = FarmState.containers(context, state, now)
	end
	return motion.containers
end

function FarmMotion.rayParams(context, state, motion, now)
	if not motion.rayParams then
		motion.rayParams = context.environment.RaycastParams.new()
		motion.rayParams.FilterType = context.environment.Enum.RaycastFilterType.Exclude
		pcallFn(function() motion.rayParams.RespectCanCollide = true end)
	end
	if now - motion.filterAt > 1 then
		motion.filterAt = now
		local ignored = motion.ignored or {}
		clear(ignored)
		for _, player in context.players:GetPlayers() do if player.Character then insert(ignored, player.Character) end end
		for _, container in FarmMotion.containers(context, state, motion, now) do insert(ignored, container) end
		motion.ignored = ignored
		motion.rayParams.FilterDescendantsInstances = ignored
	end
	return motion.rayParams
end

function FarmMotion.floor(context, state, motion, position, offset, depth, now)
	local hit = context.workspace:Raycast(position + rayUp(offset or 0.5), rayDown(depth or 50),
		FarmMotion.rayParams(context, state, motion, now))
	return hit and hit.Position.Y or nil
end

function FarmMotion.coinInfo(context, state, motion, coin, now)
	if motion.info[coin] then return motion.info[coin] end
	local position = coin.Position
	local surface = FarmMotion.floor(context, state, motion, position, 0.5, 40, now) or position.Y - 3
	local hide = vec3(position.X, surface - 3.8, position.Z)
	local info = {surf = surface, hide = hide, exposed = FarmMotion.floor(context, state, motion, hide, 0, 7, now) ~= nil}
	motion.info[coin] = info
	return info
end

function FarmMotion.murderPenalty(state, position, murderer)
	if not murderer then return 0 end
	local distance = (position - murderer).Magnitude
	if distance < 24 then return state.avoidMurder and 1000000 or 300 end
	if distance < 48 then return (48 - distance) * 2 end
	return 0
end

function FarmMotion.choose(context, state, motion, position, murderer, now)
	local chosen, lowest
	for _, container in FarmMotion.containers(context, state, motion, now) do
		if not container.Parent then continue end
		for _, coin in container:GetChildren() do
			if not FarmState.validCoin(context, state, coin) or (motion.skip[coin] or 0) >= now or motion.pending[coin] then continue end
			local info = FarmMotion.coinInfo(context, state, motion, coin, now)
			local score = (info.hide - position).Magnitude + math.max(0, coin.Position.Y - info.hide.Y) * 1.2
			if info.exposed then score += 25 end
			score += FarmMotion.murderPenalty(state, coin.Position, murderer)
			if not lowest or score < lowest then chosen, lowest = coin, score end
		end
	end
	if chosen and state.avoidMurder and lowest >= 1000000 then return nil end
	return chosen, lowest
end

function FarmMotion.jump(context, motion, root, destination, forced, now)
	if not forced and (destination - root.Position).Magnitude <= 1000 then return false end
	root.CFrame = context.environment.CFrame.new(destination)
	root.AssemblyLinearVelocity, root.AssemblyAngularVelocity = V3_ZERO, V3_ZERO
	motion.goT, motion.jumps = now, (motion.jumps or 0) + 1
	return true
end

function FarmMotion.hideAt(context, state, motion, root, now)
	local floor = FarmMotion.floor(context, state, motion, root.Position, 9, 30, now)
	if not floor then return root.Position end
	local position = root.Position
	local result = vec3(position.X, math.min(position.Y, floor - 3.8), position.Z)
	motion.lastHide = result
	return result
end

function FarmMotion.canShootAt(context, position, root)
	local environment, workspace = context.environment, context.workspace
	local character = root.Parent
	local head = character and character:FindFirstChild("Head")
	if not head then return true end
	local attachment = root:FindFirstChild("GunRaycastAttachment")
	local ray = environment.RaycastParams.new()
	ray.FilterType, ray.FilterDescendantsInstances = environment.Enum.RaycastFilterType.Exclude, {character}
	if not attachment then
		local overlap = environment.OverlapParams.new()
		overlap.FilterType, overlap.FilterDescendantsInstances = environment.Enum.RaycastFilterType.Exclude, {character}
		return #workspace:GetPartBoundsInBox(environment.CFrame.new(position + vec3(0, 1, 0)),
			vec3(5, 4.5, 5), overlap) == 0
	end
	local vector, frame = environment.Vector3, environment.CFrame
	local headLocal, muzzle = root.CFrame:PointToObjectSpace(head.Position), attachment.CFrame
	local offsets = {vector.zero, vector.new(0.2, 0, 0), vector.new(-0.2, 0, 0), vector.new(0, 0.2, 0), vector.new(0, -0.2, 0)}
	local function clear(pose)
		local endpoint = (pose * muzzle).Position
		for _, offset in offsets do
			local origin = pose * (headLocal + offset)
			local direction = endpoint - origin
			if direction.Magnitude > 0.001 and workspace:Raycast(origin, direction * ((direction.Magnitude + 0.6) / direction.Magnitude), ray) then return false end
		end
		return true
	end
	for index = 0, 7 do
		local pose = frame.new(position) * frame.Angles(0, index * math.pi / 4, 0)
		if clear(pose) and clear(pose * frame.Angles(0, math.rad(25), 0)) and clear(pose * frame.Angles(0, -math.rad(25), 0)) then return true end
	end
	return false
end

function FarmMotion.findShootSpot(context, root, position, startDepth)
	local vector = context.environment.Vector3
	local minimum = context.workspace.FallenPartsDestroyHeight + 25
	local depth = startDepth or 0
	for offset = depth, depth + 48, 2 do
		local candidate = position - vector.new(0, offset, 0)
		if candidate.Y < minimum then break end
		if FarmMotion.canShootAt(context, candidate, root) then return candidate, offset end
	end
	return position - vector.new(0, depth, 0), depth
end

function FarmMotion.shootSpot(context, state, motion, root, now)
	local spot = motion.spot
	local vector = context.environment.Vector3
	if not spot or vector.new(spot.X - root.Position.X, 0, spot.Z - root.Position.Z).Magnitude > 10 then
		motion.spotBase = FarmMotion.hideAt(context, state, motion, root, now)
		motion.spot, motion.spotD = FarmMotion.findShootSpot(context, root, motion.spotBase, 0)
		motion.spotT = now
		return motion.spot
	end
	if (spot - root.Position).Magnitude < 1 and now - (motion.spotT or 0) > 1 then
		local guard = rawgetFn(globals, "__skidafMuzzle")
		if type(guard) == "table" and guard.at and now - guard.at < 0.2 and guard.blocked then
			motion.spot, motion.spotD = FarmMotion.findShootSpot(context, root, motion.spotBase or spot, (motion.spotD or 0) + 2)
		end
		motion.spotT = now
	end
	return motion.spot
end

function FarmMotion.skip(context, state, coin)
	state.skipped[coin] = true
	taskDelay(30, function() state.skipped[coin] = nil end)
end

function FarmMotion.underMap(context, state, motion, options)
	local now, root, velocity, gyro, character = options.time, options.root, options.velocity, options.gyro, options.character
	local murderer, gun = options.murderer, options.gun
	local speed = clamp(tonumberFn(context.configuration.farm.speed) or 21, 8, 22)
	local coin = motion.coin
	if gun then coin = gun end
	if not gun then
		if coin and not FarmState.validCoin(context, state, coin) then
			if motion.phase == "rise" and motion.riseFrom then
				insert(motion.learn, coin.Position.Y - root.Position.Y)
				if #motion.learn > 60 then remove(motion.learn, 1) end
			end
			motion.got, motion.coin, motion.phase, coin = motion.got + 1, nil, "go", nil
		end
		if not coin or motion.phase == "go" and now - (motion.pickT or 0) > 0.3 then
			motion.pickT = now
			local candidate, score = FarmMotion.choose(context, state, motion, root.Position, murderer, now)
			if candidate and candidate ~= coin then
				local current
				if coin and FarmState.validCoin(context, state, coin) then
					local info = FarmMotion.coinInfo(context, state, motion, coin, now)
					current = (info.hide - root.Position).Magnitude + math.max(0, coin.Position.Y - info.hide.Y) * 1.2
						+ (info.exposed and 25 or 0) + FarmMotion.murderPenalty(state, coin.Position, murderer)
				end
				if not current or score + 6 < current then
					motion.coin, motion.phase, motion.goT, motion.tries, coin = candidate, "go", now, motion.tries + 1, candidate
				end
			end
		end
	end
	if not coin then
		FarmMotion.move(context, root, velocity, gyro, FarmMotion.hideAt(context, state, motion, root, now), options.delta, speed)
		motion.phase = "wait"
		return
	end
	local info = FarmMotion.coinInfo(context, state, motion, coin, now)
	if motion.phase ~= "rise" then
		if motion.phase ~= "go" then motion.phase, motion.goT = "go", now end
		local force = state.firstJump and coin ~= gun
		if force then state.firstJump = false end
		FarmMotion.jump(context, motion, root, info.hide, force, now)
		local distance = FarmMotion.move(context, root, velocity, gyro, info.hide, options.delta, speed)
		if distance < 0.7 then motion.phase, motion.riseFrom, motion.dwellFrom = "rise", now, nil; return end
		if now - (motion.goT or now) > distance / math.max(speed, 1) + 4 then
			FarmMotion.skip(context, state, coin)
			motion.coin, motion.gunTarget, motion.fails, motion.phase = nil, nil, motion.fails + 1, "go"
		end
		return
	end
	if murderer and coin ~= gun then
		local distance = vec3(coin.Position.X - murderer.X, 0, coin.Position.Z - murderer.Z).Magnitude
		if distance < 12 then motion.skip[coin], motion.coin, motion.phase = now + 3, nil, "go"; return end
	end
	local attempts = motion.att[coin] or 0
	local gap = math.max(0.6, motion.gapT - 0.45 * attempts)
	local destination = vec3(info.hide.X, math.max(coin.Position.Y - gap, info.hide.Y), info.hide.Z)
	local distance = FarmMotion.move(context, root, velocity, gyro, destination, options.delta, speed)
	if now - (motion.touchAt or 0) >= 1 / 30 then motion.touchAt = now; FarmMotion.touch(context, character, coin) end
	if distance < 0.3 then
		motion.dwellFrom = motion.dwellFrom or now
		if now - motion.dwellFrom >= 0.1 + (coin == gun and 0.25 or 0) then
			motion.att[coin] = attempts + 1
			if attempts + 1 >= 4 then FarmMotion.skip(context, state, coin); motion.fails += 1 end
			if attempts + 1 < 4 then motion.pending[coin] = {t = now + 0.9, gap = gap} end
			if coin == gun then motion.gunTarget = nil end
			motion.coin, motion.dwellFrom, motion.phase = nil, nil, "go"
			return
		end
	end
	if now - (motion.riseFrom or now) > 1.4 then
		FarmMotion.skip(context, state, coin)
		if coin == gun then motion.gunTarget = nil end
		motion.coin, motion.fails, motion.phase = nil, motion.fails + 1, "go"
	end
end

function FarmMotion.fast(context, state, motion, options)
	local now, root, velocity, gyro, character = options.time, options.root, options.velocity, options.gyro, options.character
	local gun, murderer = options.gun, options.murderer
	local speed = clamp(tonumberFn(context.configuration.farm.fastSpeed) or 24, 8, 24)
	local coin = motion.coin
	if coin and coin ~= gun and (not FarmState.validCoin(context, state, coin) or motion.pending[coin]) then
		if not FarmState.validCoin(context, state, coin) then motion.got += 1 end
		motion.coin, coin = nil, nil
	end
	local target = gun
	if not target then
		if not coin or now - (motion.pickT or 0) > 0.3 then
			motion.pickT = now
			local best, lowest
			for _, container in FarmMotion.containers(context, state, motion, now) do
				if not container.Parent then continue end
				for _, candidate in container:GetChildren() do
					if not FarmState.validCoin(context, state, candidate) or (motion.skip[candidate] or 0) >= now or motion.pending[candidate] then continue end
					local score = (candidate.Position - root.Position).Magnitude + FarmMotion.murderPenalty(state, candidate.Position, murderer)
					if not lowest or score < lowest then best, lowest = candidate, score end
				end
			end
			if best and state.avoidMurder and lowest >= 1000000 then best = nil end
			if best and best ~= coin and (not coin or lowest + 6 < (coin.Position - root.Position).Magnitude + FarmMotion.murderPenalty(state, coin.Position, murderer)) then
				motion.coin, motion.goT, motion.tries, coin = best, now, motion.tries + 1, best
			end
		end
		target = coin
	end
	if not target then velocity.Velocity, motion.phase = V3_ZERO, "wait"; return end
	motion.phase = "go"
	local force = state.firstJump and target ~= gun
	if force then state.firstJump = false end
	FarmMotion.jump(context, motion, root, target.Position, force, now)
	local distance = FarmMotion.move(context, root, velocity, gyro, target.Position, options.delta, speed)
	if distance < 4 then FarmMotion.touch(context, character, target) end
	if distance < 1 then
		motion.dwellFrom = motion.dwellFrom or now
		if now - motion.dwellFrom >= (target == gun and 0.25 or 0.05) then
			if target == gun then motion.gunTarget = nil end
			if target ~= gun then motion.pending[target] = {t = now + 0.9} end
			motion.coin, motion.dwellFrom = nil, nil
		end
		return
	end
	motion.dwellFrom = nil
	if now - (motion.goT or now) > distance / speed + 4 then
		FarmMotion.skip(context, state, target)
		if target == gun then motion.gunTarget = nil end
		motion.coin, motion.fails = nil, motion.fails + 1
	end
end

function FarmMotion.setTouch(context, state, motion, target, now)
	local teleport = motion.tp
	teleport.ct = teleport.ct or {}
	for coin in teleport.ct do
		if coin ~= target and coin.Parent then continue end
		if coin.Parent then pcallFn(function() coin.CanTouch = true end) end
		teleport.ct[coin] = nil
	end
	for _, container in FarmMotion.containers(context, state, motion, now) do
		if not container.Parent then continue end
		for _, coin in container:GetChildren() do
			if coin == target or teleport.ct[coin] or not coin:IsA("BasePart") or not coin.CanTouch or not coin:FindFirstChild("TouchInterest") then continue end
			teleport.ct[coin] = true
			pcallFn(function() coin.CanTouch = false end)
		end
	end
end

function FarmMotion.restoreTouch(motion)
	local teleport = motion.tp
	if not teleport or not teleport.ct then return end
	for coin in teleport.ct do
		if coin.Parent and not coin:GetAttribute("Collected") then pcallFn(function() coin.CanTouch = true end) end
	end
	teleport.ct = nil
end

function FarmMotion.teleportPick(context, state, motion, now, murderer, previous, current)
	local coins, teleport = {}, motion.tp
	for _, container in FarmMotion.containers(context, state, motion, now) do
		if not container.Parent then continue end
		for _, coin in container:GetChildren() do
			if not FarmState.validCoin(context, state, coin) or (motion.skip[coin] or 0) >= now then continue end
			insert(coins, coin)
			teleport.valid = teleport.valid or setmetatable({}, {__mode = "k"})
			teleport.valid[coin] = true
		end
	end
	if #coins == 0 then return nil end
	if previous and (coins[1].Position - previous).Magnitude > 1000 then previous = nil end
	local best, lowest, currentScore
	for _, coin in coins do
		local nearest, second, third = math.huge, math.huge, math.huge
		for _, other in coins do
			if other == coin then continue end
			local distance = (other.Position - coin.Position).Magnitude
			if distance < nearest then nearest, second, third = distance, nearest, second; continue end
			if distance < second then second, third = distance, second; continue end
			if distance < third then third = distance end
		end
		local score = previous and ((coin.Position - previous).Magnitude + 0.25 * (math.min(nearest, 120) + math.min(second, 120)))
			or math.min(nearest, 300) + math.min(second, 300) + math.min(third, 300)
		score += FarmMotion.murderPenalty(state, coin.Position, murderer)
		if coin == current then currentScore = score end
		if not lowest or score < lowest then best, lowest = coin, score end
	end
	if best and state.avoidMurder and lowest >= 1000000 then return nil end
	return best, lowest, currentScore
end

function FarmMotion.home(context, motion, now)
	if motion.homeCF and now - (motion.homeAt or 0) < 5 then return motion.homeCF end
	motion.homeAt, motion.homeCF = now, nil
	local lobby = context.workspace:FindFirstChild("RegularLobby") or context.workspace:FindFirstChild("Lobby")
	local spawns = lobby and lobby:FindFirstChild("Spawns")
	if not spawns then return nil end
	local total, count = V3_ZERO, 0
	for _, part in spawns:GetDescendants() do
		if part:IsA("BasePart") then total, count = total + part.Position, count + 1 end
	end
	if count > 0 then motion.homeCF = context.environment.CFrame.new(total / count + vec3(0, 4, 0)) end
	return motion.homeCF
end

function FarmMotion.teleportReference(context, state, motion, root, now, tickTime)
	local teleport = motion.tp
	if teleport.lastAt == nil then
		teleport.lastAt = motion.evAt or 0
		if motion.evAt and now - motion.evAt < 20 then teleport.lastPos = motion.evPos end
		teleport.seenEv = motion.evAt or 0
		if not motion.evAt and state.coinsStarted > 0 and tickTime - state.coinsStarted > 5 then teleport.cold = now + 2.5 end
	end
	local event = motion.evAt
	if not event or event <= (teleport.seenEv or 0) then return end
	teleport.seenEv = event
	if event <= teleport.lastAt then return end
	teleport.lastAt = event
	if teleport.touchC and event - (teleport.touchT or 0) < 1.5 then teleport.lastPos = teleport.touchC.Position; return end
	local position, nearest, selected = root and root.Position, nil, nil
	for coin in teleport.valid or {} do
		if not coin.Parent or not coin:GetAttribute("Collected") or not position then continue end
		local distance = (coin.Position - position).Magnitude
		if distance < 14 and (not nearest or distance < nearest) then nearest, selected = distance, coin end
	end
	if selected then teleport.lastPos = selected.Position; return end
	teleport.lastPos, teleport.cold = nil, event + 3
end

function FarmMotion.teleport(context, state, motion, options)
	local now, root, velocity, character, gun = options.time, options.root, options.velocity, options.character, options.gun
	local teleport = motion.tp
	local home = FarmMotion.home(context, motion, now) or teleport.start
	teleport.start = teleport.start or root.CFrame
	velocity.Velocity = V3_ZERO
	FarmMotion.teleportReference(context, state, motion, root, now, options.tickTime)
	local function returnHome(phase, force)
		motion.phase = phase
		if home and (force or (root.Position - home.Position).Magnitude > 6) then root.CFrame = home end
		root.AssemblyLinearVelocity = V3_ZERO
	end
	if teleport.cold and not gun and now < teleport.cold then returnHome("wait"); return end
	local coin = teleport.coin
	if coin then
		local isGun = coin == gun
		local collected = isGun and (coin.Parent == nil or options.hasGun) or not isGun and not FarmState.validCoin(context, state, coin)
		local done = false
		if collected then
			if isGun then motion.gunTarget = nil end
			if not isGun and coin:GetAttribute("Collected") then motion.got += 1 end
			if not isGun and teleport.touching then
				if now > teleport.lastAt then teleport.lastAt = now end
				teleport.lastPos = coin.Position
				local latency = now - (teleport.at or now)
				if latency > 0 and latency < 0.6 then motion.tpLat = clamp((motion.tpLat or 0.1) * 0.8 + latency * 0.2, 0.03, 0.3) end
			end
			done = true
		end
		if not collected then
			if teleport.touching and now - teleport.at > 0.9 then
				FarmMotion.skip(context, state, coin)
				motion.fails += 1
				if isGun then motion.gunTarget = nil end
				done = true
			end
			if gun and not isGun then done = true end
		end
		if done then teleport.coin, teleport.touching = nil, false; returnHome("home", true); return end
	end
	if options.full and not gun then returnHome("full"); return end
	if not teleport.coin then
		local target = gun or FarmMotion.teleportPick(context, state, motion, now, options.murderer, teleport.lastPos)
		if not target then returnHome("home"); return end
		teleport.coin, teleport.touching, teleport.at = target, false, now
		teleport.hide = target == gun and target.Position or FarmMotion.coinInfo(context, state, motion, target, now).hide
		motion.tries += 1
		FarmMotion.setTouch(context, state, motion, target, now)
		teleport.ctAt = now
	end
	coin = teleport.coin
	if now - (teleport.ctAt or 0) > 0.1 then
		teleport.ctAt = now
		FarmMotion.setTouch(context, state, motion, coin, now)
	end
	local isGun = coin == gun
	if not isGun and not teleport.touching and now - (teleport.rpAt or 0) > 0.2 then
		teleport.rpAt = now
		local target, score, currentScore = FarmMotion.teleportPick(context, state, motion, now, options.murderer, teleport.lastPos, coin)
		if target and target ~= coin and (not currentScore or score + 2 < currentScore) then
			coin, teleport.coin, teleport.at = target, target, now
			teleport.hide = FarmMotion.coinInfo(context, state, motion, target, now).hide
			FarmMotion.setTouch(context, state, motion, target, now)
			teleport.ctAt = now
		end
	end
	local arrival = now
	if not isGun and teleport.lastPos and (coin.Position - teleport.lastPos).Magnitude < 1000 then
		local speed = clamp(tonumberFn(context.configuration.farm.tpSpeed) or 25, 10, 26)
		arrival = math.max(teleport.lastAt, teleport.lastAt + (coin.Position - teleport.lastPos).Magnitude / speed - 0.4 * (motion.tpLat or 0.1))
	end
	if not teleport.touching and now < arrival - 0.35 then returnHome("wait"); return end
	root.CFrame = context.environment.CFrame.new(teleport.hide)
	root.AssemblyLinearVelocity = V3_ZERO
	if teleport.touching or now >= arrival then
		if not teleport.touching then teleport.touching, teleport.at = true, now end
		teleport.touchC, teleport.touchT = coin, now
		FarmMotion.touch(context, character, coin)
		motion.phase = "tp"
		return
	end
	motion.phase = "wait"
end

function FarmMotion.ensureMover(context, root, humanoid, withoutGyro)
	local environment = context.environment
	local velocity = root:FindFirstChild("skidafBV")
	if not velocity then
		velocity = instNew("BodyVelocity")
		velocity.Name, velocity.MaxForce, velocity.P = "skidafBV", vec3(9e9, 9e9, 9e9), 30000
		velocity.Velocity = V3_ZERO
		velocity:SetAttribute("skidafMine", true)
		velocity.Parent = root
	end
	local gyro = root:FindFirstChild("skidafBG")
	if withoutGyro and gyro then pcallFn(function() gyro:Destroy() end); gyro = nil end
	if not withoutGyro and not gyro then
		gyro = instNew("BodyGyro")
		gyro.Name, gyro.MaxTorque, gyro.P = "skidafBG", vec3(9e9, 9e9, 9e9), 30000
		gyro:SetAttribute("skidafMine", true)
		gyro.CFrame = environment.CFrame.lookAt(root.Position, root.Position + vec3(root.CFrame.LookVector.X, 0, root.CFrame.LookVector.Z + 1e-4))
		gyro.Parent = root
	end
	if humanoid and not humanoid.PlatformStand then pcallFn(function() humanoid.PlatformStand = true end) end
	return velocity, gyro
end

function FarmMotion.walkSpeed(context)
	return math.clamp(tonumber(context.configuration.farm.speed) or 21, 8, 22)
end

function FarmMotion.move(context, root, velocity, gyro, destination, delta, speed)
	local direction = destination - root.Position
	local distance = direction.Magnitude
	velocity.Velocity = distance < 0.05 and V3_ZERO or direction.Unit * math.min(speed, distance / math.max(delta, 1 / 60))
	local horizontal = vec3(direction.X, 0, direction.Z)
	if gyro and horizontal.Magnitude > 0.4 then gyro.CFrame = context.environment.CFrame.lookAt(root.Position, root.Position + horizontal.Unit) end
	return distance
end

function FarmMotion.reset(context, motion, character)
	pcallFn(function()
		local root = character and character:FindFirstChild("HumanoidRootPart")
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if root then
			for _, name in {"skidafBV", "skidafBG"} do local object = root:FindFirstChild(name); if object then object:Destroy() end end
		end
		if character then
			for _, part in character:GetDescendants() do
				if part:IsA("BasePart") then part.CanCollide = part ~= root end
			end
		end
		if humanoid and humanoid.PlatformStand then
			humanoid.PlatformStand = false
			if humanoid.Health > 0 then humanoid:ChangeState(context.environment.Enum.HumanoidStateType.GettingUp) end
		end
	end)
	if motion.ctRestore then pcallFn(motion.ctRestore) end
	motion.phase, motion.coin, motion.hold = "idle", nil, nil
end

function FarmMotion.updatePending(context, state, motion, now)
	for coin, entry in motion.pending do
		if type(entry) ~= "table" then continue end
		if FarmState.validCoin(context, state, coin) then
			if now > entry.t then
				motion.pending[coin] = nil
				motion.gapT, motion.miss = math.max(1, motion.gapT - 0.25), (motion.miss or 0) + 1
			end
			continue
		end
		motion.pending[coin] = nil
		motion.gapT, motion.ok = math.min(6, motion.gapT + 0.08), (motion.ok or 0) + 1
	end
end

local FarmRuntime = {}

FarmRuntime.MapFarm = {}

function FarmRuntime.MapFarm.create(context)
	local environment = context.environment
	local farm = {file = "skidaf/mm2_mapfarm.json", data = {}, dirty = false, K = 1.3, first = setmetatable({}, {__mode = "k"})}
	farm.SEED = {house2 = 20.1, hospital3 = 21.7, office3 = 23.4, mansion2 = 24.7, hotel2 = 24.8, bank2 = 25,
		policestation = 25.2, factory = 26.5, biolab = 27, manor = 27.4, barn = 29.2, researchfacility = 29.9,
		vampirescastle = 30.2, farmhouse = 30.9, spaceship = 31.9, mineshaft = 34.7, workplace = 39, milbase = 41.8,
		christmasitaly = 26.5, skivillage = 28.0, skivillageregularmode = 28.0, skivillage6v6 = 25.5,
		toyshop = 24.5, logcabin = 25.0, workshop = 26.0, santaworkshop = 26.0, icecastle = 29.5}
	pcallFn(function()
		if type(environment.isfile) ~= "function" or not environment.isfile(farm.file) then return end
		local data = context.http:JSONDecode(environment.readfile(farm.file))
		if type(data) == "table" then farm.data = data end
	end)
	farm.alias = type(farm.data.__alias) == "table" and farm.data.__alias or {}
	farm.data.__alias = farm.alias
	if farm.alias.hotel == nil then farm.alias.hotel = "hotel2" end
	if farm.alias.vampirecastle == nil then farm.alias.vampirecastle = "vampirescastle" end
	farm.key = function(name) return (string.lower(tostringFn(name or "")):gsub("[^%w]", "")) end
	farm.rec = function(key)
		if type(farm.data[key]) ~= "table" then farm.data[key] = {h = 0, d = 0, nn = 0, nnN = 0} end
		return farm.data[key]
	end
	farm.merge = function(key, target)
		farm.alias[key] = target
		local source = farm.data[key]
		if type(source) == "table" then
			local result = farm.rec(target)
			for _, field in {"h", "d", "nn", "nnN"} do result[field] = (tonumberFn(result[field]) or 0) + (tonumberFn(source[field]) or 0) end
			farm.data[key] = nil
		end
		farm.dirty = true
	end
	farm.guess = function(key, exists)
		for _, suffix in {"2", "3"} do if exists(key .. suffix) then return key .. suffix end end
		local base = key:match("^(.-)%d+$")
		if base and base ~= "" and exists(base) then return base end
		return nil
	end
	farm.fix = function(exists)
		local merges = {}
		for key, record in farm.data do
			if key == "__alias" or type(record) ~= "table" or exists(key) then continue end
			local target = type(farm.alias[key]) == "string" and farm.alias[key] or farm.guess(key, exists)
			if target then insert(merges, {key, target}) end
		end
		for _, pair in merges do farm.merge(pair[1], pair[2]) end
	end
	farm.ckey = function(name, map)
		local key = farm.key(name)
		if type(farm.alias[key]) == "string" then return farm.alias[key] end
		local vote = sharedVoteDbg
		if not vote or type(vote.isKey) ~= "function" or vote.isKey(key) then return key end
		local guess = farm.guess(key, vote.isKey)
		if guess then farm.merge(key, guess); return guess end
		local win, first = vote.lastWin, map and farm.first[map]
		if not first or type(win) ~= "table" or type(win.k) ~= "string" or not vote.isKey(win.k) then return key end
		local time = tonumberFn(win.t) or 0
		if first < time - 1 or first - time >= 120 then return key end
		if farm.alias[win.k] ~= nil then return key end
		farm.merge(key, win.k)
		return win.k
	end
	farm.measured = function(key)
		local record = farm.data[key]
		return type(record) == "table" and ((tonumberFn(record.h) or 0) >= 12 or (tonumberFn(record.nnN) or 0) >= 3) or false
	end
	farm.map = function()
		for _, map in context.workspace:GetChildren() do
			if not map:IsA("Model") or not map:FindFirstChild("CoinContainer") then continue end
			if not farm.first[map] then farm.first[map] = clock() end
			return map
		end
		return nil
	end
	farm.at = function()
		local motion = sharedMotion
		local teleport = motion and motion.tp
		if teleport and teleport.touchC and teleport.touchC.Parent and clock() - (teleport.touchT or 0) < 1.5 then
			return teleport.touchC.Position
		end
		local character = context.player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		return root and root.Position or nil
	end
	farm.hop = function()
		local now, map, position = clock(), farm.map(), farm.at()
		if position and map and farm.lp and farm.lk == map.Name and now - (farm.lt or 0) < 6 then
			local distance = (position - farm.lp).Magnitude
			if distance < 400 then
				local record = farm.rec(farm.ckey(map.Name, map))
				record.h = (tonumberFn(record.h) or 0) + 1
				record.d = (tonumberFn(record.d) or 0) + distance
				if record.h > 400 then record.h, record.d = record.h / 2, record.d / 2 end
				farm.dirty = true
			end
		end
		farm.lp, farm.lt, farm.lk = position, now, map and map.Name or nil
	end
	farm.calib = function()
		local hops, nearest = 0, 0
		for _, record in farm.data do
			if type(record) ~= "table" or (tonumberFn(record.h) or 0) < 15 or (tonumberFn(record.nnN) or 0) < 3 then continue end
			hops += record.d / record.h
			nearest += record.nn / record.nnN
		end
		if hops > 0 and nearest > 0 then farm.K = clamp(hops / nearest, 0.8, 3) end
	end
	farm.hopOf = function(key)
		local record = farm.data[key]
		if type(record) == "table" then
			if (tonumberFn(record.h) or 0) >= 12 then return record.d / record.h end
			if (tonumberFn(record.nnN) or 0) >= 3 then return record.nn / record.nnN * farm.K end
		end
		return farm.SEED[key]
	end
	farm.save = function()
		if not farm.dirty or type(environment.writefile) ~= "function" then return end
		farm.dirty = false
		pcallFn(function()
			if type(environment.isfolder) == "function" and not environment.isfolder("skidaf") and type(environment.makefolder) == "function" then
				environment.makefolder("skidaf")
			end
			environment.writefile(farm.file, context.http:JSONEncode(farm.data))
		end)
	end
	return farm
end

function FarmRuntime.MapFarm.sample(farm)
	local map = farm.map()
	local container = map and map:FindFirstChild("CoinContainer")
	if not container then return end
	local positions = {}
	for _, coin in container:GetChildren() do
		local vis = coin:FindFirstChild("CoinVisual")
		if coin:IsA("BasePart") and coin:FindFirstChild("TouchInterest") and not coin:GetAttribute("Collected")
			and not coin:GetAttribute("Delete") and not coin:GetAttribute("RoundEnd")
			and not (vis and (vis:GetAttribute("Collected") or vis:GetAttribute("RoundEnd"))) then
			insert(positions, coin.Position)
		end
	end
	if #positions < 8 then return end
	local total = 0
	for index, position in positions do
		local nearest = math.huge
		for other, target in positions do
			if index ~= other then nearest = math.min(nearest, (position - target).Magnitude) end
		end
		total += math.min(nearest, 300)
	end
	local record = farm.rec(farm.ckey(map.Name, map))
	record.nn = (tonumberFn(record.nn) or 0) + total / #positions
	record.nnN = (tonumberFn(record.nnN) or 0) + 1
	if record.nnN > 200 then record.nn, record.nnN = record.nn / 2, record.nnN / 2 end
	farm.dirty = true
end

function FarmRuntime.MapFarm.install(context, active)
	local farm, environment = FarmRuntime.MapFarm.create(context), context.environment
	sharedMapFarm = farm
	taskSpawn(function()
		local saved = clock()
		while active() do
			taskWait(3)
			pcallFn(FarmRuntime.MapFarm.sample, farm)
			if clock() - saved > 20 then
				saved = clock()
				pcallFn(farm.calib)
				farm.save()
			end
		end
	end)
	return farm
end

function FarmRuntime.zombie(context)
	local duel = rawgetFn(globals, "__skidafDuel")
	if type(duel) == "table" and duel.on and duel.mode == "Zombie" then return duel end
	return nil
end

function FarmRuntime.zombieTarget(context, motion, root, duel)
	if not duel or duel.mine ~= "prey" or context.configuration.farm.zShoot == false then return nil end
	local best, bestDistance, current, currentDistance
	for _, player in context.players:GetPlayers() do
		if not duel.isFoe(player) then continue end
		local character = duel.alive(player)
		local target = character and character:FindFirstChild("HumanoidRootPart")
		if not target or target.Position.Y <= context.workspace.FallenPartsDestroyHeight + 30 then continue end
		local distance = (target.Position - root.Position).Magnitude
		if not bestDistance or distance < bestDistance then best, bestDistance = character, distance end
		if character == motion.zCur then current, currentDistance = character, distance end
	end
	if current and best ~= current and currentDistance < bestDistance + 8 then best = current end
	motion.zCur = best
	return best
end

function FarmRuntime.zombieFling(context, state, motion, duel, root, now)
	local environment, globals = context.environment, globals
	local fling = sharedFlingPersist
	if state.flinging or tickNow() - (state.lastFling or 0) < 1 or type(fling) ~= "function" then return end
	motion.zfs = motion.zfs or {}
	local best, lowest
	for _, player in context.players:GetPlayers() do
		if not duel.isFoe(player) or now < (motion.zfs[player] or 0) then continue end
		local character = duel.alive(player)
		local target = character and character:FindFirstChild("HumanoidRootPart")
		if not target or target.Position.Y <= context.workspace.FallenPartsDestroyHeight + 30 then continue end
		local backpack = player:FindFirstChildOfClass("Backpack")
		local gun = character:FindFirstChild("Gun") or backpack and backpack:FindFirstChild("Gun")
		local score = (target.Position - root.Position).Magnitude + (gun and 0 or 100000)
		if not lowest or score < lowest then best, lowest = player, score end
	end
	if not best then return end
	state.flinging, state.lastFling = true, tickNow()
	local antiFling = state.antiFling
	state.antiFling = false
	taskSpawn(function()
		local ok, result = pcallFn(fling, best, {time = 12, stop = function()
			local character = context.player.Character
			local humanoid = character and character:FindFirstChildOfClass("Humanoid")
			return not state.enabled or not state.round or not humanoid or humanoid.Health <= 0 or not FarmRuntime.zombie(context)
				or not duel.isFoe(best) or context.configuration.farm.zFling == false
		end})
		state.antiFling, state.flinging, state.lastFling = antiFling, false, tickNow()
		if not ok or not result then motion.zfs[best] = clock() + 6 end
	end)
end

FarmRuntime.TOUCH_PARTS = {"HumanoidRootPart", "UpperTorso", "Torso", "LowerTorso", "Head"}

function FarmRuntime.touchTarget(environment, handle, target)
	for _, name in FarmRuntime.TOUCH_PARTS do
		local part = target:FindFirstChild(name)
		if not part then continue end
		pcallFn(function()
			environment.firetouchinterest(handle, part, 0)
			environment.firetouchinterest(handle, part, 1)
			environment.firetouchinterest(part, handle, 0)
			environment.firetouchinterest(part, handle, 1)
		end)
	end
end

function FarmRuntime.killAll(context)
	local character, environment = context.player.Character, context.environment
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not root or not humanoid or humanoid.Health <= 0 then return end
	local knife = character:FindFirstChild("Knife")
	if not knife then
		local backpack = context.player:FindFirstChild("Backpack")
		knife = backpack and backpack:FindFirstChild("Knife")
		if knife and knife:IsA("Tool") then knife.Parent = character end
	end
	if not knife then return end
	local handle = knife:FindFirstChild("Handle") or knife:FindFirstChildWhichIsA("BasePart")
	if not handle or not environment.firetouchinterest then return end
	for _, player in context.players:GetPlayers() do
		if player == context.player or not player.Character then continue end
		local target = player.Character
		local targetHumanoid, targetRoot = target:FindFirstChild("Humanoid"), target:FindFirstChild("HumanoidRootPart")
		if not targetHumanoid or targetHumanoid.Health <= 0 or not targetRoot then continue end
		FarmRuntime.touchTarget(environment, handle, target)
		pcallFn(function() knife:Activate() end)
	end
end

function FarmRuntime.trackMurderer(context, motion, character, now)
	if not character then return end
	local root = character:FindFirstChild("HumanoidRootPart")
	if not root then return end
	local track = motion.track
	if not track or track.target ~= character then
		track = {target = character, samples = {}}
		motion.track = track
	end
	local samples = track.samples
	local lastSample = samples[#samples]
	if not lastSample or now - lastSample.t >= 1 / 120 then
		samples[#samples + 1] = {t = now, p = root.Position}
		while #samples > 0 and now - samples[1].t > 0.6 do remove(samples, 1) end
		if #samples > 48 then remove(samples, 1) end
	end
	local aimState = sharedAimState
	if not aimState then
		aimState = {on = false, bypass = false, target = nil}
		sharedAimState = aimState
	end
	aimState.on, aimState.target, aimState.untilT = true, character, now + 0.5
	aimState.context, aimState.motion = context, motion
end

function FarmRuntime.predictedPos(context, motion, character)
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not root then return nil end
	local velocity = V3_ZERO
	local track = motion.track
	if track and track.target == character and #track.samples >= 2 then
		local last = track.samples[#track.samples]
		local sumT, sumTT, count = 0, 0, 0
		local sumP, sumTP = V3_ZERO, V3_ZERO
		for _, sample in ipairs(track.samples) do
			local elapsed = sample.t - last.t
			if elapsed >= -0.35 then
				count += 1
				sumT += elapsed
				sumTT += elapsed * elapsed
				sumP += sample.p
				sumTP += sample.p * elapsed
			end
		end
		if count >= 2 then
			local denominator = count * sumTT - sumT * sumT
			if denominator > 1e-9 then velocity = (sumTP * count - sumP * sumT) / denominator end
		end
	end
	local horizontal = vec3(velocity.X, 0, velocity.Z)
	if horizontal.Magnitude > 150 then horizontal = horizontal.Unit * 150 end
	velocity = vec3(horizontal.X, clamp(velocity.Y, -60, 60), horizontal.Z)
	local ping = 0.08
	pcallFn(function() ping = tonumberFn(context.player:GetNetworkPing()) or ping end)
	local lead = clamp(0.07 + ping, 0.07, 0.4)
	return root.Position + velocity * lead
end

function FarmRuntime.aimShot(context, motion, character)
	local endpoint = FarmRuntime.predictedPos(context, motion, character)
	if not endpoint then return nil end
	local own = context.player.Character
	local ownRoot = own and own:FindFirstChild("HumanoidRootPart")
	local muzzle = ownRoot and ownRoot:FindFirstChild("GunRaycastAttachment")
	local origin = muzzle and muzzle.WorldPosition or nil
	if not origin then
		local camera = context.workspace.CurrentCamera
		origin = camera and camera.CFrame.Position or ownRoot and ownRoot.Position or endpoint
	end
	local direction = endpoint - origin
	if direction.Magnitude < 0.3 then return nil end
	local blocked = false
	pcallFn(function()
		local params = context.environment.RaycastParams.new()
		params.FilterType = context.environment.Enum.RaycastFilterType.Exclude
		params.FilterDescendantsInstances = {own, character}
		local hit = context.workspace:Raycast(origin, direction, params)
		if hit and hit.Instance ~= character and not hit.Instance:IsDescendantOf(character) then blocked = true end
	end)
	local api = sharedFarmApi
	local piercer = not api or type(api.getPiercer) ~= "function" or api.getPiercer() ~= false
	if blocked and piercer then
		local unit = direction.Unit
		return endpoint - unit * 1.5, endpoint + unit * 3
	end
	return origin, endpoint
end

function FarmRuntime.fireAim(context, motion, character, remote)
	if not remote or not character or not character.Parent then return false end
	local now = clock()
	if motion.aimPendingTarget == character and now - (motion.aimPendingT or 0) < 0.45 then return true end
	local origin, endpoint = FarmRuntime.aimShot(context, motion, character)
	if not origin then return false end
	local aimState = sharedAimState
	if aimState then aimState.bypass = true end
	local sent = pcallFn(function()
		remote:FireServer(context.environment.CFrame.new(origin, endpoint), context.environment.CFrame.new(endpoint))
	end)
	if aimState then aimState.bypass = false end
	if sent then
		motion.aimPendingTarget, motion.aimPendingT = character, now
		motion.shots, motion.shotAt = (motion.shots or 0) + 1, now
	end
	return sent == true
end

function FarmRuntime.installAimHook(context, motion)
	local aimState = sharedAimState
	if not aimState then
		aimState = {on = false, bypass = false, target = nil}
		sharedAimState = aimState
	end
	aimState.context, aimState.motion = context, motion
	if aimState.hooked or aimState.failed then return aimState.hooked == true end
	local environment = context.environment
	if type(environment.hookmetamethod) ~= "function" or type(environment.getnamecallmethod) ~= "function"
		or type(environment.newcclosure) ~= "function" then
		aimState.failed = true
		return false
	end
	local original
	local function intercept(remote, ...)
		local ok, method = pcallFn(environment.getnamecallmethod)
		if not ok or method ~= "FireServer" or aimState.bypass or not aimState.on or not aimState.target
			or (aimState.untilT and clock() >= aimState.untilT) then
			return original(remote, ...)
		end
		if environment.checkcaller then
			local callerOk, caller = pcallFn(environment.checkcaller)
			if callerOk and caller then return original(remote, ...)
			end
		end
		local handled = false
		pcallFn(function()
			if remote.Name == "Shoot" and remote.Parent and remote.Parent.Name == "Gun" then
				handled = FarmRuntime.fireAim(aimState.context, aimState.motion, aimState.target, remote)
			end
		end)
		if handled then return end
		return original(remote, ...)
	end
	local hookOk = pcallFn(function()
		original = environment.hookmetamethod(game, "__namecall", environment.newcclosure(intercept))
	end)
	aimState.hooked = hookOk and type(original) == "function" or false
	if not aimState.hooked then aimState.failed = true end
	return aimState.hooked
end

function FarmRuntime.shoot(context, motion, target)
	local character = context.player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not target or not character or not humanoid or humanoid.Health <= 0 then return false end
	if not character:FindFirstChild("Gun") then
		local backpack = context.player:FindFirstChild("Backpack")
		local gun = backpack and backpack:FindFirstChild("Gun")
		if not gun then return false end
		pcallFn(function() humanoid:EquipTool(gun) end)
		return true
	end
	local root = character:FindFirstChild("HumanoidRootPart")
	local gyro = root and root:FindFirstChild("skidafBG")
	if gyro then pcallFn(function() gyro:Destroy() end) end
	local aim = rawgetFn(globals, "__skidafAimX")
	if aim and aim.alive and type(aim.fireFor) == "function" then
		if (type(aim.ready) ~= "function" or aim.ready()) and not aim.queued
			and not (aim.pending and not aim.pending.dead and clock() - (aim.pending.t or 0) < 0.5) then
			local ok, sent = pcallFn(aim.fireFor, target, true, false)
			if ok and sent then motion.shots, motion.shotAt = (motion.shots or 0) + 1, clock() end
		end
		return true
	end
	if type(globals.__skidafShotMurder) == "function" then pcallFn(globals.__skidafShotMurder); return true end
	local gun = character:FindFirstChild("Gun")
	local shootRemote = gun and gun:FindFirstChild("Shoot")
	if shootRemote then
		FarmRuntime.installAimHook(context, motion)
		return FarmRuntime.fireAim(context, motion, target, shootRemote)
	end
	local camera = context.workspace.CurrentCamera
	local targetRoot = target:FindFirstChild("HumanoidRootPart") or target:FindFirstChild("Head")
	if camera and targetRoot then pcallFn(function() camera.CFrame = context.environment.CFrame.lookAt(camera.CFrame.Position, targetRoot.Position) end) end
	if gun then pcallFn(function() gun:Activate() end) end
	return true
end

function FarmRuntime.resetMotion(motion)
	FarmMotion.restoreTouch(motion)
	motion.coin, motion.hold, motion.gunTarget = nil, nil, nil
	motion.lastHide, motion.idleHold, motion.shootTarget = nil, nil, nil
	motion.holdSpot, motion.holdTarget, motion.holdTargetAt = nil, nil, nil
	motion.info, motion.skip, motion.pending, motion.att, motion.tp = {}, {}, {}, {}, {}
	if motion.phase ~= "idle" then motion.phase = "go" end
end

function FarmRuntime.setEnabled(context, state, motion, enabled)
	state.enabled = enabled
	local antiCoin = globals.__skidafAntiCoinInfo
	if enabled and globals.__skidafAntiCoin and antiCoin and type(antiCoin.set) == "function" then
		state.restoreAntiCoin = true
		pcallFn(antiCoin.set, false)
	end
	if not enabled and state.restoreAntiCoin then
		state.restoreAntiCoin = false
		if antiCoin and type(antiCoin.set) == "function" then pcallFn(antiCoin.set, true) end
	end
	if enabled then state.firstJump = true; motion.idleHold = nil; motion.phase = "idle"; return end
	state.active = false
	FarmMotion.restoreTouch(motion)
	motion.phase = "idle"
end

function FarmRuntime.installRejoin(context, api)
	local environment, globals = context.environment, globals
	local state = {busy = false, tries = 0}
	state.key = function()
		local key = rawgetFn(globals, "script_key")
		if type(key) ~= "string" or key == "" then key = rawgetFn(environment._G or {}, "script_key") end
		if type(key) == "string" and key ~= "" then return key end
		return nil
	end
	state.queue = function()
		local queue = environment.syn and environment.syn.queue_on_teleport or environment.queue_on_teleport
			or environment.queueonteleport or environment.fluxus and environment.fluxus.queue_on_teleport
		if type(queue) ~= "function" then return false end
		local key = state.key()
		local prefix = key and string.format("script_key = %q\npcall(function() getgenv().script_key = %q end)\n", key, key) or ""
				local source = prefix .. 'if not game:IsLoaded() then game.Loaded:Wait() end\ntask.wait(1)\nif getgenv().__skidafAutoFarmStandalone then return end\nlocal claim = {queuedAt = os.clock()}\ngetgenv().__skidafAutoFarmStandalone = claim\nlocal ok = pcall(function() loadstring(game:HttpGet("https://filho.wtf/TESTFAA.lua"))() end)\nif not ok and getgenv().__skidafAutoFarmStandalone == claim then getgenv().__skidafAutoFarmStandalone = nil end'
		local queued = pcallFn(queue, source)
		if queued then
			pcallFn(function()
				if environment.makefolder and environment.isfolder and not environment.isfolder("autoexec") then environment.makefolder("autoexec") end
				if environment.writefile then environment.writefile("autoexec/TESTFAA.lua", source) end
			end)
		end
		return queued
	end
	state.onKick = function(message)
		pcallFn(function()
			local webhook = sharedWebhook
			if type(webhook) == "table" and type(webhook.onKick) == "function" then taskSpawn(webhook.onKick, message) end
		end)
		if state.busy or context.configuration.farm.rejoin == false or not api.getEnabled() then return end
		local text = tostringFn(message or ""):lower()
		for _, blocked in {"same account", "another device", "different device", "banned", "anti stealer"} do
			if text:find(blocked, 1, true) then return end
		end
		state.busy, state.msg = true, tostringFn(message or "")
		state.queued = state.queue()
		taskSpawn(function()
			while true do
				state.tries += 1
				pcallFn(function()
					if state.tries <= 2 then
						context.teleport:TeleportToPlaceInstance(environment.game.PlaceId, environment.game.JobId, context.player)
						return
					end
					context.teleport:Teleport(environment.game.PlaceId, context.player)
				end)
				local wait = state.tries <= 6 and 10 or (state.tries <= 12 and 30 or 60)
				local waited = 0
				while waited < wait and context.isAlive() do
					if state.retryNow then state.retryNow = false; break end
					taskWait(0.5)
					waited += 0.5
				end
			end
		end)
	end
	if context.guiService.ErrorMessageChanged then
		context.connect(context.guiService.ErrorMessageChanged, function(message)
			if type(message) ~= "string" or message == "" then
				pcallFn(function() message = context.guiService:GetErrorMessage() end)
			end
			if type(message) == "string" and message ~= "" then state.onKick(message) end
		end)
	end
	if context.teleport.TeleportInitFailed then
		context.connect(context.teleport.TeleportInitFailed, function()
			if state.busy then state.retryNow = true end
		end)
	end
	taskSpawn(function()
		local overlay
		while context.isAlive() and not overlay do
			local promptGui = context.coreGui:FindFirstChild("RobloxPromptGui")
			overlay = promptGui and promptGui:FindFirstChild("promptOverlay")
			if not overlay then taskWait(1) end
		end
		if not overlay then return end
		local function handlePrompt(prompt)
			taskWait(0.5)
			local message = ""
			pcallFn(function() message = context.guiService:GetErrorMessage() end)
			if message == "" then
				pcallFn(function()
					for _, label in prompt:GetDescendants() do
						if label:IsA("TextLabel") and #label.Text > #message then message = label.Text end
					end
				end)
			end
			state.onKick(message ~= "" and message or "disconnected")
		end
		context.connect(overlay.ChildAdded, function(prompt)
			if prompt.Name ~= "ErrorPrompt" then return end
			handlePrompt(prompt)
		end)
		local existing = overlay:FindFirstChild("ErrorPrompt")
		if existing then handlePrompt(existing) end
	end)
	return state
end
function FarmRuntime.holdIdle(context, state, motion, character, root, humanoid, now, delta)
	if not root or not humanoid then
		if motion.phase ~= "idle" then FarmMotion.reset(context, motion, character) end
		return
	end
	local method = context.configuration.farm.method
	if method ~= "Teleport" and method ~= "Fast" then method = "Under Map" end
	if motion.idleMethod ~= method then
		motion.idleMethod, motion.idleHold, motion.lastHide = method, nil, nil
	end
	local spot = motion.idleHold or motion.lastHide or motion.hold
	if not spot and not state.round then
		if motion.phase ~= "idle" then FarmMotion.reset(context, motion, character) end
		return
	end
	if method == "Teleport" then
		local tp = motion.tp
		local home = FarmMotion.home(context, motion, now) or (tp and tp.start)
		local targetPos = home and home.Position or spot or root.Position
		local velocity = FarmMotion.ensureMover(context, root, humanoid, false)
		velocity.Velocity = V3_ZERO
		root.AssemblyLinearVelocity = V3_ZERO
		if (root.Position - targetPos).Magnitude > 6 then
			pcallFn(function() root.CFrame = context.environment.CFrame.new(targetPos) end)
		end
		motion.phase = "wait"
		return
	end
	if method == "Fast" then
		spot = motion.idleHold or root.Position
		motion.idleHold = spot
		local velocity, gyro = FarmMotion.ensureMover(context, root, humanoid, false)
		FarmMotion.move(context, root, velocity, gyro, spot, delta or 1 / 60,
			clamp(tonumberFn(context.configuration.farm.fastSpeed) or 24, 8, 24))
		motion.phase = "wait"
		return
	end
	spot = spot or root.Position
	motion.idleHold = spot
	local target = motion.holdTarget
	if not target or motion.holdSpot ~= spot or now - (motion.holdTargetAt or 0) >= 0.5 then
		local floorY = FarmMotion.floor(context, state, motion, spot, 9, 30, now)
		target = floorY and vec3(spot.X, math.min(spot.Y, floorY - 3.8), spot.Z) or spot
		motion.holdSpot, motion.holdTarget, motion.holdTargetAt = spot, target, now
	end
	motion.lastHide = target
	local velocity, gyro = FarmMotion.ensureMover(context, root, humanoid, false)
	FarmMotion.move(context, root, velocity, gyro, target, delta or 1 / 60,
		clamp(tonumberFn(context.configuration.farm.speed) or 21, 8, 22))
	motion.phase = "wait"
end

function FarmRuntime.applyPerformance(context, state, active)
	if state.disable3D and set3DRendering then
		if active and not state.renderOff then
			state.renderOff = true
			pcallFn(set3DRendering, false)
		elseif not active and state.renderOff then
			state.renderOff = false
			pcallFn(set3DRendering, true)
		end
	elseif state.renderOff then
		state.renderOff = false
		pcallFn(set3DRendering, true)
	end
	if state.capFps and setFpsCap then
		local desiredFps = clamp(state.fpsCap or 30, 5, 240)
		if active and not state.fpsCapped then
			state.prevFps = getFpsCap and getFpsCap() or nil
			state.fpsCapped, state.fpsApplied = true, desiredFps
			pcallFn(setFpsCap, desiredFps)
		elseif active and state.fpsCapped and state.fpsApplied ~= desiredFps then
			state.fpsApplied = desiredFps
			pcallFn(setFpsCap, desiredFps)
		elseif not active and state.fpsCapped then
			state.fpsCapped = false
			pcallFn(setFpsCap, state.prevFps or 999)
		end
	elseif state.fpsCapped then
		state.fpsCapped = false
		pcallFn(setFpsCap, state.prevFps or 999)
	end
end

local FlingFeature = {}

function FlingFeature.down(context, state, target, duration, options)
	options = options or {}
	if state.busy then return false, "busy" end
	if not target or not target.Parent then return false, "no-target" end
	local targetHumanoid = target:FindFirstChildOfClass("Humanoid")
	local targetRoot = target:FindFirstChild("HumanoidRootPart") or target:FindFirstChild("Head")
	if not targetHumanoid or not targetRoot or targetHumanoid.Health <= 0 then return false, "dead" end
	local character = context.player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not humanoid or not root or humanoid.Health <= 0 then return false, "me" end
	local environment, workspace, run = context.environment, context.workspace, context.runService
	local vector, frame, globals = environment.Vector3, environment.CFrame, environment.getgenv()
	local now = environment.os.clock
	state.busy = true
	duration = tonumber(duration) or 0.8
	flingFlags.manual, flingFlags.touch = true, true
	flingFlags.invisPause = now() + duration + 1.5
	if state.fpdh == nil then state.fpdh = workspace.FallenPartsDestroyHeight end
	local home, camera = options.home or root.CFrame, workspace.CurrentCamera
	local subject, seated, platform = camera and camera.CameraSubject, true, false
	pcall(function() seated = humanoid:GetStateEnabled(environment.Enum.HumanoidStateType.Seated) end)
	pcall(function() platform = humanoid.PlatformStand end)
	pcall(function() workspace.FallenPartsDestroyHeight = 0 / 0 end)
	pcall(function() humanoid:SetStateEnabled(environment.Enum.HumanoidStateType.Seated, false) end)
	if options.cam ~= false then pcall(function() if camera then camera.CameraSubject = targetHumanoid end end) end
	local parts = {}
	pcall(function()
		for _, part in target:GetDescendants() do if part:IsA("BasePart") then table.insert(parts, {part, part.CanCollide}) end end
	end)
	local function disableCollision()
		for _, entry in parts do
			local part = entry[1]
			if part.Parent and part.CanCollide then pcall(function() part.CanCollide = false end) end
		end
	end
	disableCollision()
	local downward, startY = tonumber(rawget(globals, "__skidafFlingDownV")) or 120000, targetRoot.Position.Y
	local aim = rawget(globals, "__skidafAimX")
	local pingOk, ping = pcall(function() return context.player:GetNetworkPing() end)
	local lead = tonumber(rawget(globals, "__skidafFlingLead")) or math.clamp((aim and tonumber(aim.L) or 0.16)
		+ (pingOk and tonumber(ping) or 0.08) * 2 + 0.05, 0.15, 0.6)
	local speeds = {1.4, 0.5, 2.3, 0.9}
	local moveOk, moving = pcall(function() return targetHumanoid.MoveDirection.Magnitude * targetHumanoid.WalkSpeed end)
	local velocity, spoofCount = targetRoot.AssemblyLinearVelocity, 0
	if velocity.Magnitude > 1500 then velocity, spoofCount = vector.zero, 1 end
	local initialSpeed = vector.new(velocity.X, 0, velocity.Z).Magnitude
	if moveOk and moving > 2 or initialSpeed > 3 or spoofCount > 0 then duration = math.max(duration, 1.2) end
	local targetPlayer = context.players:GetPlayerFromCharacter(target)
	local userId = targetPlayer and targetPlayer.UserId
	state.leadMem = state.leadMem or {}
	local multiplier = 1
	local positions, candidates, offsets = {}, {}, {0, 0.3, 0.55, 0.8}
	local started, frames, done, result, minimumVelocity, minimumY = now(), 0, false, "timeout", 0, startY
	local lastTarget, teleported, lastSelf, firstPosition, filtered, filteredAt = targetRoot.Position, false, nil, nil, nil, nil
	local predicted, predictedAt, teleportAt = nil, nil, nil
	local params = environment.RaycastParams.new()
	params.FilterType, params.FilterDescendantsInstances = environment.Enum.RaycastFilterType.Exclude, {character, target}
	pcall(function() params.RespectCanCollide = true end)
	local stepped = run.Stepped:Connect(function()
		if done then return end
		pcall(function() root.AssemblyLinearVelocity, root.AssemblyAngularVelocity = vector.zero, vector.zero end)
		disableCollision()
	end)
	local heartbeat = run.Heartbeat:Connect(function()
		if done then return end
		frames += 1
		if not target.Parent or not targetRoot.Parent or targetHumanoid.Health <= 0 then done, result = true, "gone"; return end
		if not root.Parent or humanoid.Health <= 0 then done, result = true, "me"; return end
		local position, actualVelocity, time = targetRoot.Position, targetRoot.AssemblyLinearVelocity, now()
		if actualVelocity.Magnitude > 1500 then spoofCount += 1 end
		local observed
		if (position - lastTarget).Magnitude > 60 then
			if spoofCount == 0 then done, result = true, "tp-target"; return end
			teleportAt = teleportAt or time
			if time - teleportAt > 0.35 then
				if position.Y < startY - 25 then done, result = true, "down"; return end
				if (position - lastTarget).Magnitude > 300 then done, result = true, "tp-target"; return end
				lastTarget, teleportAt, observed = position, nil, position
			end
			if not observed then observed = lastTarget end
		end
		if not observed then lastTarget, teleportAt, observed = position, nil, position end
		table.insert(positions, {time, observed})
		while #positions > 2 and time - positions[1][1] > 0.25 do table.remove(positions, 1) end
		local measured = actualVelocity
		if spoofCount > 0 then
			local elapsed = time - positions[1][1]
			measured = elapsed > 0.06 and (observed - positions[1][2]) / elapsed or vector.zero
		end
		if lastSelf and (root.Position - lastSelf).Magnitude > 30 then done, result, teleported = true, "tp-me", true; return end
		minimumVelocity, minimumY = math.min(minimumVelocity, measured.Y), math.min(minimumY, observed.Y)
		if observed.Y < startY - 25 then done, result = true, "down"; return end
		if measured.Y < -250 then done, result = true, "falling"; return end
		if now() - started > duration then done = true; return end
		if firstPosition and (root.Position - firstPosition).Magnitude > 60 and (observed - firstPosition).Magnitude > 55 then done, result = true, "far"; return end
		local horizontal = vector.new(measured.X, 0, measured.Z)
		local movementOk, direction, speed = pcall(function() return targetHumanoid.MoveDirection, targetHumanoid.WalkSpeed end)
		local movement = horizontal
		if movementOk and direction and direction.Magnitude > 0.1 then
			local desired = vector.new(direction.X, 0, direction.Z).Unit * math.clamp(tonumber(speed) or 16, 0, 60)
			movement = horizontal.Magnitude > 40 and horizontal or desired:Lerp(horizontal, 0.25)
		end
		local movingNow = movement.Magnitude > 2
		local timeNow, targetPosition, height = now(), observed, nil
		if movingNow then
			if filtered and filteredAt then
				local limit = 30 * math.clamp(timeNow - filteredAt, 1 / 240, 0.05)
				local delta = vector.new(observed.X - filtered.X, 0, observed.Z - filtered.Z)
				if delta.Magnitude > limit then delta = delta.Unit * limit end
				filtered = vector.new(filtered.X + delta.X, observed.Y, filtered.Z + delta.Z)
			end
			if not filtered then filtered = observed end
			local cycle = frames % 8
			multiplier = offsets[cycle % 4 + 1]
			local delta = movement * multiplier
			if delta.Magnitude > 25 then delta = delta.Unit * 25 end
			if delta.Magnitude > 0.1 then
				local ok, hit = pcall(function() return workspace:Raycast(filtered, delta, params) end)
				if ok and hit then delta = delta.Unit * math.max(0, hit.Distance - 1.5) end
			end
			table.insert(candidates, {timeNow, multiplier})
			while #candidates > 0 and timeNow - candidates[1][1] > 1.2 do table.remove(candidates, 1) end
			targetPosition, height = filtered + delta, cycle < 4 and 1.4 or -0.6
		end
		if not movingNow then height = speeds[frames % #speeds + 1] end
		pcall(function()
			humanoid.PlatformStand = true
			local position = vector.new(targetPosition.X, math.max(targetPosition.Y, startY - 3) + height, targetPosition.Z)
			if predicted and predictedAt and not movingNow then
				local limit = (tonumber(rawget(globals, "__skidafFlingMaxSpeed")) or 20) * math.clamp(timeNow - predictedAt, 1 / 240, 0.05)
				local delta = vector.new(position.X - predicted.X, 0, position.Z - predicted.Z)
				if delta.Magnitude > limit then
					local reduced = predicted + delta.Unit * limit
					position = vector.new(reduced.X, position.Y, reduced.Z)
				end
			end
			local grounded = workspace:Raycast(position, vector.new(0, -15, 0), params) ~= nil
			if not grounded then
				local fallback = vector.new(lastTarget.X, math.max(lastTarget.Y, startY - 3) + height, lastTarget.Z)
				if (movingNow or not predicted or vector.new(fallback.X - predicted.X, 0, fallback.Z - predicted.Z).Magnitude
					<= (tonumber(rawget(globals, "__skidafFlingMaxSpeed")) or 20) * 0.05)
					and workspace:Raycast(fallback, vector.new(0, -15, 0), params) then position, grounded = fallback, true end
			end
			if movingNow then
				local direction = movement.Unit
				root.CFrame = frame.lookAt(position, position + vector.new(-direction.Z, 0, direction.X))
			end
			if not movingNow then root.CFrame = frame.new(position) end
			root.AssemblyAngularVelocity = vector.zero
			if grounded and movingNow then
				root.AssemblyLinearVelocity = vector.new(movement.X, -downward, movement.Z)
				local spin = tonumber(rawget(globals, "__skidafFlingSpin")) or 60000
				root.AssemblyAngularVelocity = vector.new(spin, spin, spin)
			end
			if grounded and not movingNow then root.AssemblyLinearVelocity = vector.new(0, -downward, 0) end
			if not grounded then root.AssemblyLinearVelocity = vector.zero end
			lastSelf, predicted, predictedAt, filteredAt = root.Position, position, timeNow, timeNow
			firstPosition = firstPosition or position
		end)
	end)
	while not done and now() - started < duration + 0.5 do run.Heartbeat:Wait() end
	done = true
	pcall(function() heartbeat:Disconnect() end)
	pcall(function() stepped:Disconnect() end)
	local function ground(position)
		local ok, hit = pcall(function()
			local filter = environment.RaycastParams.new()
			filter.FilterType, filter.FilterDescendantsInstances = environment.Enum.RaycastFilterType.Exclude, {character, target}
			return workspace:Raycast(position + vector.new(0, 2, 0), vector.new(0, -90, 0), filter) ~= nil
		end)
		return ok and hit
	end
	local ok, position = pcall(function() return root.Position end)
	local restore = not teleported and not (ok and (position - home.Position).Magnitude > 35 and ground(position))
		and (ground(home.Position) or not (ok and ground(position)))
	local restoreAt, stable = now(), 0
	while restore and now() - restoreAt < 1.5 do
		if not root.Parent then break end
		pcall(function() root.AssemblyLinearVelocity, root.AssemblyAngularVelocity, root.CFrame = vector.zero, vector.zero, home end)
		run.Heartbeat:Wait()
		local valid, distance = pcall(function() return (root.Position - home.Position).Magnitude end)
		if valid and distance > 20 then break end
		stable = valid and distance < 3 and stable + 1 or 0
		if stable >= 3 then break end
	end
	pcall(function() root.AssemblyLinearVelocity, root.AssemblyAngularVelocity = vector.zero, vector.zero end)
	pcall(function() humanoid.PlatformStand = platform end)
	pcall(function() if humanoid.Health > 0 then humanoid:ChangeState(environment.Enum.HumanoidStateType.GettingUp) end end)
	pcall(function() humanoid:SetStateEnabled(environment.Enum.HumanoidStateType.Seated, seated) end)
	pcall(function() if camera and subject then camera.CameraSubject = subject end end)
	for _, entry in parts do
		if entry[1].Parent and entry[1].CanCollide ~= entry[2] then pcall(function() entry[1].CanCollide = entry[2] end) end
	end
	if state.fpdh ~= nil then
		local height = state.fpdh
		state.fpdh = nil
		pcall(function() workspace.FallenPartsDestroyHeight = height end)
	end
	flingFlags.invisPause = now() + 0.2
	if userId and (result == "down" or result == "falling") and initialSpeed > 3 then
		local best, distance = nil, math.huge
		for index = #candidates, 1, -1 do
			local difference = math.abs(candidates[index][1] - (now() - lead))
			if difference < distance then best, distance = candidates[index][2], difference end
		end
		if best then state.leadMem[userId] = best end
	end
	flingFlags.last = string.format("down res=%s frames=%d dy=%.1f vmin=%.0f V=%d", result, frames, minimumY - startY, minimumVelocity, downward)
	flingFlags.log = type(flingFlags.log) == "table" and flingFlags.log or {}
	table.insert(flingFlags.log, string.format("%s %s spd=%.0f lead=%.2f mult=%.2f mem=%s res=%s fr=%d t=%.2f dy=%.1f vmin=%.0f spoof=%d",
		environment.os.date("%H:%M:%S"), tostring(target.Name), initialSpeed, lead, multiplier, tostring(userId and state.leadMem[userId]),
		result, frames, now() - started, minimumY - startY, minimumVelocity, spoofCount))
	while #flingFlags.log > 10 do table.remove(flingFlags.log, 1) end
	flingFlags.manual, flingFlags.touch, state.busy = false, false, false
	return result == "down" or result == "falling" or result == "gone", result
end

function FlingFeature.persist(context, state, player, options)
	options = type(options) == "table" and options or {}
	if not player or player == context.player or not player.Parent then return false, "bad" end
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not root then return false, "no-target" end
	state.token += 1
	local token, startY, duration, started = state.token, root.Position.Y, tonumber(options.time) or 10, context.environment.os.clock()
	local environment, globals = context.environment, context.environment.getgenv()
	local result, attempts, low = "timeout", 0, nil
	state.target = player
	local function validTarget()
		local current = player.Character
		local humanoid = current and current:FindFirstChildOfClass("Humanoid")
		local currentRoot = current and current:FindFirstChild("HumanoidRootPart")
		if not player.Parent or not current or not humanoid or not currentRoot or humanoid.Health <= 0 or current ~= character then return nil, "gone" end
		local roles = context.roles()
		local role = roles and roles[player.Name]
		if type(role) == "table" and (role.Dead == true or role.Killed == true) then return nil, "dead" end
		if currentRoot.Position.Y < startY - 25 then
			low = low or environment.os.clock()
			if environment.os.clock() - low >= 0.25 then return nil, "down" end
		end
		if currentRoot.Position.Y >= startY - 25 then low = nil end
		return current
	end
	while environment.os.clock() - started < duration do
		if token ~= state.token then result = "cancel"; break end
		if not context.isAlive() then result = "unload"; break end
		if type(options.stop) == "function" then
			local ok, stop = pcall(options.stop)
			if ok and stop then result = "stop"; break end
		end
		local target, reason = validTarget()
		if not target then result = reason; break end
		local own = context.player.Character
		local humanoid = own and own:FindFirstChildOfClass("Humanoid")
		if not humanoid or humanoid.Health <= 0 then result = "me"; break end
		if state.active or state.busy then environment.task.wait(0.05); continue end
		attempts, state.active, flingFlags.manual = attempts + 1, true, true
		local ok, error = pcall(FlingFeature.down, context, state, target, tonumber(options.dur) or 0.8)
		if not ok then flingFlags.last = "down err " .. tostring(error) end
		flingFlags.manual, flingFlags.touch, state.active = false, false, false
		local finished = environment.os.clock()
		while environment.os.clock() - finished < 0.3 do
			environment.task.wait(0.05)
			if not validTarget() then break end
		end
	end
	if token == state.token then state.target = nil end
	flingFlags.log = type(flingFlags.log) == "table" and flingFlags.log or {}
	table.insert(flingFlags.log, string.format("%s persist %s tries=%d t=%.1f res=%s",
		environment.os.date("%H:%M:%S"), player.Name, attempts, environment.os.clock() - started, result))
	while #flingFlags.log > 10 do table.remove(flingFlags.log, 1) end
	return result == "gone" or result == "dead" or result == "down", result
end

function FlingFeature.player(context, state, player)
	if state.active or state.busy or not player or player == context.player or not player.Parent then return end
	local character = player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not humanoid or humanoid.Health <= 0 then return end
	state.active, flingFlags.manual = true, true
	context.environment.task.spawn(function()
		local ok, error = pcall(FlingFeature.down, context, state, character, 0.8)
		local globals = context.environment.getgenv()
		if not ok then flingFlags.last = "down err " .. tostring(error) end
		flingFlags.manual, flingFlags.touch, state.active = false, false, false
	end)
end


function FarmRuntime.tick(context, state, motion, runtime, delta)
	local environment, globals = context.environment, context.environment.getgenv()
	local now, tickTime = environment.os.clock(), environment.tick()
	local character = context.player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local alive = humanoid and humanoid.Health > 0
	if character ~= runtime.character then runtime.character = character; motion.lastHide = nil; motion.idleHold = nil end
	FarmRuntime.applyPerformance(context, state, true)
	if now - runtime.roundAt >= 0.5 then
		runtime.roundAt = now
		for _, container in FarmState.containers(context, state, now) do
			if not container.Parent or #container:GetChildren() == 0 then continue end
			if state.coinsStarted == 0 then state.coinsStarted = tickTime end
			if not state.round then state.round, state.firstJump = true, true end
			break
		end
		local ok, roles = pcall(context.roles)
		state.active = state.enabled and alive and ok and FarmState.canFarm(context, state, roles) or false
	end
	if state.enabled and state.round and alive and not state.active and motion.phase ~= "idle" then
		motion.cfLost = motion.cfLost or now
		if now - motion.cfLost < 1.5 then
			if root and humanoid then
				local velocity = FarmMotion.ensureMover(context, root, humanoid, false)
				velocity.Velocity = environment.Vector3.zero
			end
			return
		end
	end
	if not state.enabled or not state.round or not alive or state.active then motion.cfLost = nil end
	if not state.enabled or not state.round or not state.active or not alive or not root or state.flinging then
		if state.enabled and not state.flinging and not flingFlags.manual and not flingFlags.touch and not sharedRoleFarmHold and root and humanoid then
			FarmRuntime.holdIdle(context, state, motion, character, root, humanoid, now, delta)
		elseif motion.phase ~= "idle" then
			FarmMotion.reset(context, motion, character)
		end
		return
	end
	if flingFlags.manual or flingFlags.touch then
		if motion.phase ~= "idle" then FarmMotion.reset(context, motion, character) end
		return
	end
	motion.idleHold = nil
	FarmMotion.updatePending(context, state, motion, now)
	local ok, roles = pcall(context.roles)
	local murderer, murderTarget
	if ok and type(roles) == "table" then
		local _, target = AimTarget.murderer(context, roles)
		murderTarget = target
		local targetRoot = target and target:FindFirstChild("HumanoidRootPart")
		murderer = targetRoot and targetRoot.Position
	end
	if murderTarget then FarmRuntime.trackMurderer(context, motion, murderTarget, now) end
	local full = FarmState.isFull(context, state, tickTime)
	local duel = FarmRuntime.zombie(context)
	local hasGun = SheriffRuntime.gun(context) ~= nil
	local zombieTarget = hasGun and not motion.gunTarget and FarmRuntime.zombieTarget(context, motion, root, duel) or nil
	motion.zTarget = zombieTarget
	local handled = false
	if duel and duel.mine == "hunt" then
		handled = true
		if not full then motion.zkN, motion.zkT = nil, nil end
		if full then
			local keepKilling = false
			local killPass = rawget(globals, "__skidafKillPass")
			if context.configuration.farm.zKill ~= false and type(killPass) == "function" and killPass() then
				local count = 0
				for _, player in context.players:GetPlayers() do if duel.isFoe(player) and duel.alive(player) then count += 1 end end
				if count ~= motion.zkN then motion.zkN, motion.zkT = count, now end
				keepKilling = now - (motion.zkT or 0) <= 10
			end
			if not keepKilling and context.configuration.farm.zFling ~= false then FarmRuntime.zombieFling(context, state, motion, duel, root, now) end
		end
	end
	if duel and duel.mine == "prey" and not (state.respawnOnFull and full) then
		handled = true
		if zombieTarget and zombieTarget.Parent and hasGun and now - (motion.shootT or 0) >= 0.15 then
			motion.shootT = now
			pcall(FarmRuntime.shoot, context, motion, zombieTarget)
		end
	end
	if full and not handled then
		local role = ok and type(roles) == "table" and roles[context.player.Name]
		local isMurderer = role and role.Role and tostring(role.Role):lower():find("murder") ~= nil
		if isMurderer and state.killAura then
			if now - (motion.killAllT or 0) >= 0.15 then motion.killAllT = now; pcall(FarmRuntime.killAll, context) end
			handled = true
		end
		local behindActive = false
		if not handled and state.shootOnFull and SheriffRuntime.gun(context) and murderer then
			local _, skidafTarget = AimTarget.murderer(context, roles)
			if skidafTarget ~= motion.shootTarget or now - (motion.shootSeen or 0) > 1 then
				motion.shootTarget, motion.shootSince = skidafTarget, now
			end
			motion.shootSeen = now
			local behind = now - motion.shootSince > 3
			if skidafTarget and not behind then
				if now - (motion.shootT or 0) >= 0.2 then motion.shootT = now; pcall(FarmRuntime.shoot, context, motion, skidafTarget) end
				handled = true
			end
			local skidafRoot = skidafTarget and skidafTarget:FindFirstChild("HumanoidRootPart")
			if behind and skidafTarget and skidafRoot then
				local look = skidafRoot.CFrame.LookVector
				local flat = environment.Vector3.new(look.X, 0, look.Z)
				if flat.Magnitude < 0.1 then
					local toMurderer = skidafRoot.Position - root.Position
					flat = environment.Vector3.new(toMurderer.X, 0, toMurderer.Z)
				end
				if flat.Magnitude < 0.1 then flat = environment.Vector3.new(0, 0, 1) end
				local behindPos = skidafRoot.Position - flat.Unit * 6
				local velocity = FarmMotion.ensureMover(context, root, humanoid, true)
				velocity.Velocity = environment.Vector3.zero
				root.AssemblyLinearVelocity = environment.Vector3.zero
				if (root.Position - behindPos).Magnitude > 6 then
					root.CFrame = environment.CFrame.new(behindPos)
				end
				if now - (motion.skidafShotT or 0) >= 0.2 then
					motion.skidafShotT = now
					local skidafShoot = context.environment.getgenv().__skidafShotMurder
					if type(skidafShoot) == "function" then pcall(skidafShoot) else pcall(FarmRuntime.shoot, context, motion, skidafTarget) end
				end
				motion.phase, handled, behindActive = "full", true, true
			end
		end
		if (not handled or behindActive) and state.flingMurderDone and not state.flinging and now - (state.lastDoneFling or 0) > 6 then
			local flingPlayer, flingCharacter = AimTarget.murderer(context, roles)
			local flingGlobals = context.environment.getgenv()
			local down, persist = sharedFlingDown, sharedFlingPersist
			if flingCharacter and type(down) == "function" then
				state.lastDoneFling, state.flinging = now, true
				environment.task.spawn(function()
					local okDown, result = pcall(down, flingCharacter, 0.8)
					state.flinging = false
					if not okDown or not result then state.lastDoneFling = now - 5 end
				end)
				handled = true
			elseif flingPlayer and type(persist) == "function" then
				state.lastDoneFling, state.flinging = now, true
				environment.task.spawn(function()
					local okPersist, result = pcall(persist, flingPlayer, {time = 6, stop = function() return not state.enabled or not state.round end})
					state.flinging = false
					if not okPersist or not result then state.lastDoneFling = now - 5 end
				end)
				handled = true
			end
		end
		if behindActive then return end
		if not handled and state.respawnOnFull and not state.forcedFull and not state.respawnPending and tickTime - (state.lastRespawn or 0) > 3 then
			state.respawnPending = true
			environment.task.delay(0.4, function()
				state.respawnPending = false
				if not FarmState.isFull(context, state, environment.tick()) or state.forcedFull then return end
				local current = context.player.Character
				local currentHumanoid = current and current:FindFirstChildOfClass("Humanoid")
				if not currentHumanoid or currentHumanoid.Health <= 0 then return end
				state.active, currentHumanoid.Health, state.lastRespawn, state.forcedFull = false, 0, environment.tick(), true
				table.clear(state.full)
			end)
		end
	end
	if now - runtime.gunAt >= 0.15 then
		runtime.gunAt = now
		local drop = state.pickGun and context.drops.findDrop() or nil
		local role = ok and type(roles) == "table" and roles[context.player.Name]
		if not drop or SheriffRuntime.gun(context) or not role or tostring(role.Role) ~= "Innocent" or role.Dead == true or role.Killed == true then
			motion.gunTarget, motion.gunSince = nil, nil
		end
		if drop and not SheriffRuntime.gun(context) and role and tostring(role.Role) == "Innocent" and role.Dead ~= true and role.Killed ~= true then
			if motion.gunSeen ~= drop then motion.gunSeen, motion.gunSince = drop, now end
			FarmMotion.touch(context, character, drop)
			if now - motion.gunSince > 0.8 and motion.gunTarget ~= drop then
				motion.gunTarget, motion.info[drop], motion.phase, motion.goT = drop, nil, "go", now
			end
		end
	end
	local gun = motion.gunTarget
	if gun and (not gun.Parent or not state.pickGun) then motion.gunTarget, gun = nil, nil end
	local method = context.configuration.farm.method
	if method ~= "Teleport" and method ~= "Fast" then method = "Under Map" end
	local aim = zombieTarget and rawget(globals, "__skidafAimX")
	local zombieReady = zombieTarget and type(aim) == "table" and aim.alive and type(aim.ready) == "function" and aim.ready() and now >= (motion.zSkip or 0)
	if zombieReady then
		motion.zSince = motion.zSince or now
		if now - motion.zSince > 3 then motion.zSkip, motion.zSince, zombieReady = now + 2, nil, false end
	end
	if not zombieReady and motion.zSince then
		motion.zSince = nil
		if motion.phase == "zshoot" then motion.phase, motion.goT = "go", now end
	end
	local zombieShooting = zombieReady and method == "Under Map"
	local shooting = full and not gun and state.shootOnFull and hasGun and murderer ~= nil
	local velocity, gyro = FarmMotion.ensureMover(context, root, humanoid, shooting)
	if zombieShooting and gyro then pcall(function() gyro:Destroy() end); gyro = nil end
	if method ~= motion.lastMethod then
		motion.lastMethod, motion.coin, motion.hold, motion.dwellFrom = method, nil, nil, nil
		FarmMotion.restoreTouch(motion)
		motion.tp = {}
	end
	if method == "Teleport" and shooting then
		if (root.Position - murderer).Magnitude > 120 then
			local near = murderer + environment.Vector3.new(14, 0, 0)
			local floor = FarmMotion.floor(context, state, motion, near, 6, 40, now)
			if floor then
				root.CFrame = environment.CFrame.new(environment.Vector3.new(near.X, floor - 3.8, near.Z))
				root.AssemblyLinearVelocity, motion.spot = environment.Vector3.zero, nil
			end
		end
		motion.phase, motion.coin, motion.tp.coin = "full", nil, nil
		FarmMotion.move(context, root, velocity, gyro, FarmMotion.shootSpot(context, state, motion, root, now), delta,
			FarmMotion.walkSpeed(context))
		return
	end
	if full and not gun and method ~= "Teleport" then
		motion.phase, motion.coin = "full", nil
		if shooting or zombieTarget then
			FarmMotion.move(context, root, velocity, gyro, FarmMotion.shootSpot(context, state, motion, root, now), delta,
				FarmMotion.walkSpeed(context))
			return
		end
		if not motion.hold or (motion.hold - root.Position).Magnitude > 60 then motion.hold = FarmMotion.hideAt(context, state, motion, root, now) end
		FarmMotion.move(context, root, velocity, gyro, motion.hold, delta, FarmMotion.walkSpeed(context))
		return
	end
	if zombieShooting then
		motion.phase = "zshoot"
		FarmMotion.move(context, root, velocity, gyro, FarmMotion.shootSpot(context, state, motion, root, now), delta,
			FarmMotion.walkSpeed(context))
		return
	end
	motion.hold, motion.spot = nil, nil
	local options = {time = now, tickTime = tickTime, root = root, velocity = velocity, gyro = gyro, character = character,
		delta = delta, gun = gun, murderer = murderer, full = full, hasGun = SheriffRuntime.gun(context) ~= nil}
	if method == "Teleport" then state.firstJump = false; FarmMotion.teleport(context, state, motion, options); return end
	if method == "Fast" then FarmMotion.fast(context, state, motion, options); return end
	FarmMotion.underMap(context, state, motion, options)
end

function FarmRuntime.install(context)
	local environment, globals = context.environment, context.environment.getgenv()
	globals.SKIDAF_FARM_MM2_VERSION = (globals.SKIDAF_FARM_MM2_VERSION or 0) + 1
	local generation = globals.SKIDAF_FARM_MM2_VERSION
	globals.SKIDAF_FARM_MM2_HEARTBEAT = true
	local state, motion = FarmState.create(context), FarmMotion.create()
	motion.ctRestore = function() FarmMotion.restoreTouch(motion) end
	sharedMotion = motion
	local api = {}
	api.setEnabled = function(value) FarmRuntime.setEnabled(context, state, motion, value) end
	api.getEnabled = function() return state.enabled end
	local setters = {Respawn = "respawnOnFull", AntiFling = "antiFling", Avoid = "avoidMurder", AutoFling = "autoFling",
		KillAura = "killAura", PickGun = "pickGun", ShootFull = "shootOnFull",
		FlingDone = "flingMurderDone", Piercer = "piercerBullet", Disable3D = "disable3D", CapFps = "capFps"}
	for name, key in setters do
		api["set" .. name] = function(value) state[key] = value; FarmState.save(context, state) end
		api["get" .. name] = function() return state[key] end
	end
	api.getSession = function() return state.session end
	api.getTotal = function() return state.total end
	api.getRate = function() return state.rate end
	api.getBag = function() return state.collected[state.lastKind] or 0, state.maxBag or 40, state.lastKind or "SnowToken" end
	api.setCoinFilter = function(value)
		if value == "All" or value == "SnowToken" or value == "Coin" then
			state.coinFilter = value
			FarmState.save(context, state)
		end
	end
	api.getCoinFilter = function() return state.coinFilter or "All" end
	api.setFpsCap = function(value) state.fpsCap = math.clamp(tonumber(value) or 30, 5, 240); FarmState.save(context, state) end
	api.getFpsCap = function() return state.fpsCap or 30 end
	api.getStatus = function()
		if not state.round then return "waiting" end
		if not state.active then return "spectating" end
		return FarmState.isFull(context, state, environment.tick()) and "full" or "farming"
	end
	sharedFarmApi = api
	local flingState = {busy = false, active = false, token = 0, target = nil}
	sharedFlingDown = function(target, duration, options) return FlingFeature.down(context, flingState, target, duration, options) end
	sharedFlingPersist = function(player, options) return FlingFeature.persist(context, flingState, player, options) end
	local function active() return globals.SKIDAF_FARM_MM2_HEARTBEAT and globals.SKIDAF_FARM_MM2_VERSION == generation and context.isAlive() end
	environment.task.spawn(function()
		pcall(function()
			local remotes = context.storage:WaitForChild("Remotes", 15)
			local extras = remotes and remotes:FindFirstChild("Extras")
			local amElite = extras and extras:FindFirstChild("AmElite")
			if amElite and amElite:IsA("RemoteFunction") then
				local okElite, elite = pcall(function() return amElite:InvokeServer() end)
				if okElite and active() then state.maxBag = elite and 50 or 40 end
			end
		end)
	end)
	FarmRuntime.installRejoin(context, api)
	local mapFarm = FarmRuntime.MapFarm.install(context, active)
	local runtime = {roundAt = 0, gunAt = 0}
	context.connect(context.runService.Heartbeat, function()
		if not active() then return end
		local nowClock = environment.os.clock()
		runtime.lastClock = runtime.lastClock or nowClock
		runtime.acc = (runtime.acc or 0) + math.min(math.max(nowClock - runtime.lastClock, 0), 0.25)
		runtime.lastClock = nowClock
		local steps = 0
		while runtime.acc >= 1 / 60 and steps < 16 do
			runtime.acc -= 1 / 60; steps += 1
			local ok, message = pcall(FarmRuntime.tick, context, state, motion, runtime, 1 / 60)
			if not ok then
				motion.err = tostring(message); FarmMotion.reset(context, motion, context.player.Character)
				if motion.errShown ~= motion.err then motion.errShown = motion.err; pcall(function() UbunLuaU:Notify({Title = I18N.tr("Auto Farm error"), Content = motion.err, Type = "Error", Duration = 5}) end) end
				runtime.acc = 0; break
			end
		end
		if steps == 0 then
			local elapsed = math.min(math.max(nowClock - (runtime.freeAt or nowClock), 0), 1 / 60)
			runtime.freeAt = nowClock
			local ok, message = pcall(FarmRuntime.tick, context, state, motion, runtime, math.max(elapsed, 1 / 240))
			if not ok then
				motion.err = tostring(message); FarmMotion.reset(context, motion, context.player.Character)
				if motion.errShown ~= motion.err then motion.errShown = motion.err; pcall(function() UbunLuaU:Notify({Title = I18N.tr("Auto Farm error"), Content = motion.err, Type = "Error", Duration = 5}) end) end
				runtime.acc = 0
			end
		end
		if runtime.acc >= 1 / 60 then runtime.acc = 0 end
	end)
	context.connect(context.runService.Stepped, function()
		if not active() or motion.phase == "idle" then return end
		local character = context.player.Character
		if not character then return end
		local parts
		if type(globals.__skidafNoclipParts) == "function" then
			local ok, result = pcall(globals.__skidafNoclipParts, character)
			if ok and type(result) == "table" then parts = result end
		end
		if not parts then
			parts = {}
			for _, part in character:GetDescendants() do if part:IsA("BasePart") then table.insert(parts, part) end end
		end
		for _, part in parts do if part.Parent and part.CanCollide then part.CanCollide = false end end
	end)
	environment.task.spawn(function()
		local remotes = context.storage:WaitForChild("Remotes", 20)
		local gameplay = remotes and remotes:WaitForChild("Gameplay", 20)
		if not gameplay or not active() then return end
		local function listen(name, callback)
			local remote = gameplay:FindFirstChild(name)
			if remote then context.connect(remote.OnClientEvent, callback) end
		end
		listen("LoadingMap", function()
			FarmState.roundStart(state, environment.tick(), false)
			state.firstJump = true
			FarmRuntime.resetMotion(motion)
		end)
		listen("RoundStart", function()
			FarmState.roundStart(state, environment.tick(), false)
			state.firstJump = true
			FarmRuntime.resetMotion(motion)
		end)
		listen("CoinsStarted", function()
			FarmState.roundStart(state, environment.tick(), true)
			state.firstJump = true
			FarmRuntime.resetMotion(motion)
		end)
		listen("RoundEndFade", function() FarmState.roundEnd(state); motion.lastHide, motion.idleHold, motion.shootTarget = nil, nil, nil; motion.holdSpot, motion.holdTarget, motion.holdTargetAt = nil, nil, nil end)
		listen("CoinCollected", function(kind, count, maximum)
			if state.enabled then pcall(mapFarm.hop) end
			motion.evAt = environment.os.clock()
			local character = context.player.Character
			local root = character and character:FindFirstChild("HumanoidRootPart")
			motion.evPos = motion.tp.touchC and motion.tp.touchC.Parent and motion.evAt - (motion.tp.touchT or 0) < 1.5
				and motion.tp.touchC.Position or root and root.Position or nil
			FarmState.coinCollected(state, environment.tick(), kind, count, maximum)
		end)
	end)
	environment.task.spawn(function()
		local history, elapsed, last = {}, 0, environment.tick()
		while active() do
			local now = environment.tick()
			if state.enabled then
				elapsed += math.min(now - last, 10)
				table.insert(history, {elapsed, state.session})
				while #history > 2 and elapsed - history[1][1] > 3600 do table.remove(history, 1) end
				local interval = history[#history][1] - history[1][1]
				if interval >= 30 then state.rate = math.max(0, math.floor((history[#history][2] - history[1][2]) / interval * 60 + 0.5)) end
			end
			environment.task.wait(2)
			last = now
		end
	end)
	environment.task.spawn(function()
		while active() do
			environment.task.wait(5)
			if state.dirty then state.dirty = false; FarmState.save(context, state) end
		end
	end)
	local function stop()
		FarmRuntime.applyPerformance(context, state, false)
		FarmRuntime.setEnabled(context, state, motion, false)
		FarmMotion.reset(context, motion, context.player.Character)
		if globals.SKIDAF_FARM_MM2_VERSION == generation then globals.SKIDAF_FARM_MM2_HEARTBEAT = false end
	end
	return state, motion, api, stop
end

FarmRuntime.Webhook = {}
FarmRuntime.Webhook.icons = {coin = "https://tr.rbxcdn.com/180DAY-05b99ddc3e957e22c4d5aebc84379760/250/250/Image/Png/noFilter", candy = "https://tr.rbxcdn.com/180DAY-f5c0d10da2fae5e61548dc89173fdab7/250/250/Image/Png/noFilter",
	mm2 = "https://tr.rbxcdn.com/180DAY-3ac5af325970a745b0156a5358174169/256/256/Image/Png/noFilter"}
FarmRuntime.Webhook.prestiges = {[0] = "", "I", "II", "III", "IV", "V", "VI", "VII", "VIII", "IX", "X"}
FarmRuntime.Webhook.statuses = {waiting = "Waiting", farming = "Farming", spectating = "Spectating", full = "Full bag"}


function FarmRuntime.Webhook.valid(url)
	return type(url) == "string" and (url:match("^https?://[%w%.]*discord%.com/api/webhooks/%d+/[%w%-_]+") ~= nil
		or url:match("^https?://[%w%.]*discordapp%.com/api/webhooks/%d+/[%w%-_]+") ~= nil
		or url:match("^offline://[%w%.]*discord%.com/api/webhooks/%d+/[%w%-_]+") ~= nil
		or url:match("^offline://[%w%.]*discordapp%.com/api/webhooks/%d+/[%w%-_]+") ~= nil)
end

function FarmRuntime.Webhook.number(value)
	local number = floor(tonumberFn(value) or 0)
	local text = tostringFn(math.abs(number)):reverse():gsub("(%d%d%d)", "%1,"):reverse()
	if text:sub(1, 1) == "," then text = text:sub(2) end
	return (number < 0 and "-" or "") .. text
end

function FarmRuntime.Webhook.duration(value)
	local seconds = math.max(0, floor(value))
	local hours, minutes = floor(seconds / 3600), floor(seconds % 3600 / 60)
	if hours > 0 then return string.format("%dh %02dm", hours, minutes) end
	return string.format("%dm %02ds", minutes, seconds % 60)
end

function FarmRuntime.Webhook.load(context)
	local environment = context.environment
	local settings = {url = "", on = false, every = 10, kick = false}
	pcallFn(function()
		if not environment.isfile or not environment.isfile("skidaf/mm2_webhook.json") then return end
		local data = context.http:JSONDecode(environment.readfile("skidaf/mm2_webhook.json"))
		if type(data) ~= "table" then return end

		if type(data.url) == "string" then settings.url = data.url end
		settings.on = data.on == true
		settings.every = clamp(tonumberFn(data.every) or 10, 1, 60)
		settings.kick = data.kick == true
	end)
	return settings
end

function FarmRuntime.Webhook.save(state)
	local environment = state.context.environment
	pcallFn(function()
		if environment.isfolder and environment.makefolder and not environment.isfolder("skidaf") then environment.makefolder("skidaf") end
		environment.writefile("skidaf/mm2_webhook.json", state.context.http:JSONEncode(state.cfg))
	end)
end

function FarmRuntime.Webhook.getIcons(state)
	if state.icons then return state.icons end

	local context, environment = state.context, state.context.environment
	state.icons = FarmRuntime.Webhook.icons
	pcallFn(function()
		local response = context.http:JSONDecode(environment.game:HttpGet("https://thumbnails.roblox.com/v1/assets?assetIds=3150319038,121588790682191&returnPolicy=PlaceHolder&size=250x250&format=Png&isCircular=false"))
		local icons = table.clone(FarmRuntime.Webhook.icons)
		for _, item in response.data or {} do
			if item.state ~= "Completed" or type(item.imageUrl) ~= "string" then continue end
			if item.targetId == 3150319038 then icons.coin = item.imageUrl end
			if item.targetId == 121588790682191 then icons.candy = item.imageUrl end
		end

		response = context.http:JSONDecode(environment.game:HttpGet("https://thumbnails.roblox.com/v1/places/gameicons?placeIds=142823291&returnPolicy=PlaceHolder&size=256x256&format=Png&isCircular=false"))
		local item = response.data and response.data[1]
		if item and item.state == "Completed" and type(item.imageUrl) == "string" then icons.mm2 = item.imageUrl end
		state.icons = icons
	end)
	return state.icons
end

function FarmRuntime.Webhook.profile(state)
	local context, environment = state.context, state.context.environment
	local result = {}
	pcallFn(function()
		local modules = context.storage:FindFirstChild("Modules")
		local profile = environment.require(modules:FindFirstChild("ProfileData"))
		local levels = environment.require(modules:FindFirstChild("LevelModule"))
		local materials = profile.Materials and profile.Materials.Owned or {}
		result.coins = tonumberFn(materials.Coins)

		local evName, curId, keyId
		pcallFn(function()
			local shared = context.storage:FindFirstChild("SharedServices")
			local evSvc = shared and shared:FindFirstChild("EventInfoService")
			local mainEv = evSvc and environment.require(evSvc):GetMainEvent()
			if type(mainEv) == "table" and mainEv.Status == "Started" and type(mainEv.EventStartInfo) == "table" then
				evName = tostringFn(mainEv.Name or mainEv.Title or "")
				curId = mainEv.EventStartInfo.CurrencyName
				keyId = mainEv.EventStartInfo.KeyName
			end
		end)
		if type(curId) == "string" and materials[curId] ~= nil then
			result.eventAmount = tonumberFn(materials[curId])
			result.eventKind = evName:lower():find("christ") and "christmas" or (evName:lower():find("hallow") and "halloween" or "event")
			result.eventLabel = result.eventKind == "christmas" and "❄️ Snow Tokens" or (result.eventKind == "halloween" and "🍬 Candies" or ("🎁 " .. curId))
		else
			local latestSnow, snowKey
			for name, value in materials do
				local year = type(name) == "string" and tonumberFn(name:match("^SnowTokens(%d+)$"))
				if year and tonumberFn(value) and (not latestSnow or year > latestSnow) then latestSnow, snowKey = year, name end
			end
			if snowKey then
				result.eventAmount, result.eventKind, result.eventLabel = tonumberFn(materials[snowKey]), "christmas", "❄️ Snow Tokens"
			else
				local latest, candy
				for name, value in materials do
					local year = type(name) == "string" and tonumberFn(name:match("^Candies(%d+)$"))
					if year and tonumberFn(value) and (not latest or year > latest) then latest, candy = year, name end
				end
				if candy then
					result.candies = tonumberFn(materials[candy])
					result.eventAmount, result.eventKind, result.eventLabel = result.candies, "halloween", "🍬 Candies"
				end
			end
		end
		if type(keyId) == "string" and tonumberFn(materials[keyId]) then
			result.eventKeys = tonumberFn(materials[keyId])
			result.eventKeyLabel = keyId:find("SnowKey") and "🔑 Minty Keys" or "🔑 Event Keys"
		end
		result.level = tonumberFn(levels.GetLevel(profile.NewXP))
		result.prestige = tonumberFn(profile.Prestige) or 0
	end)
	return result
end

function FarmRuntime.Webhook.embed(state, kind, reason)
	local context, environment = state.context, state.context.environment
	local api = sharedFarmApi
	local icons = FarmRuntime.Webhook.getIcons(state)
	local session = api and api.getSession and api.getSession() or 0
	local rate = api and api.getRate and api.getRate() or 0
	local total = api and api.getTotal and api.getTotal() or 0
	local status = api and api.getStatus and api.getStatus() or "waiting"
	local profile = FarmRuntime.Webhook.profile(state)
	local number = FarmRuntime.Webhook.number
	local fields = {
		{name = I18N.tr("🎒 Session"), value = "**+" .. number(session) .. "**", inline = true},
		{name = I18N.tr("📈 Per hour"), value = "~" .. number(rate * 60), inline = true},
		{name = I18N.tr("🆕 Since last report"), value = "+" .. number(math.max(session - (state.lastSess or 0), 0)), inline = true},
	}
	if profile.eventAmount ~= nil then insert(fields, {name = I18N.tr(profile.eventLabel or "❄️ Snow Tokens"), value = number(profile.eventAmount), inline = true}) end
	if profile.eventKeys ~= nil then insert(fields, {name = I18N.tr(profile.eventKeyLabel or "🔑 Minty Keys"), value = number(profile.eventKeys), inline = true}) end
	if profile.coins then insert(fields, {name = I18N.tr("🪙 Coins"), value = number(profile.coins), inline = true}) end
	insert(fields, {name = I18N.tr("🏆 All-time farmed"), value = number(total), inline = true})
	if profile.level then
		local prestige = FarmRuntime.Webhook.prestiges[profile.prestige or 0] or tostringFn(profile.prestige)
		insert(fields, {name = I18N.tr("⭐ Level"), value = tostringFn(profile.level) .. (prestige ~= "" and " · " .. prestige or ""), inline = true})
	end
	insert(fields, {name = I18N.tr("📍 Status"), value = I18N.tr(FarmRuntime.Webhook.statuses[status] or tostringFn(status)), inline = true})
	insert(fields, {name = I18N.tr("⏱ Runtime"), value = FarmRuntime.Webhook.duration(clock() - state.startAt), inline = true})

	local title = I18N.tr(kind == "test" and "Webhook Connected" or "Auto Farm Report")
	local color = profile.eventKind == "christmas" and 5162239 or (profile.eventKind == "halloween" and 16753920 or 16104778)
	local description = string.format(I18N.tr("**Player** `%s`\n**Server** `%s`"), context.player.Name, tostringFn(environment.game.JobId):sub(1, 8))
	if kind == "kick" then
		title, color = I18N.tr("Disconnected"), 15158332
		description ..= "\n" .. I18N.tr("**Reason** ") .. tostringFn(reason or I18N.tr("Connection lost")):sub(1, 300)
	end
	return {author = {name = "Murder Mystery 2 | skidaf", icon_url = icons.mm2}, title = title, description = description, color = color,
		thumbnail = {url = profile.candies ~= nil and icons.candy or icons.coin}, fields = fields,
		timestamp = environment.DateTime.now():ToIsoDate()}
end

function FarmRuntime.Webhook.post(state, payload)
	local environment = state.context.environment
	local request = environment.syn and environment.syn.request or environment.http_request or environment.request or environment.http and environment.http.request
	if type(request) ~= "function" then return false, "no http" end

	local body = state.context.http:JSONEncode(payload)
	local ok, response = pcallFn(request, {Url = state.cfg.url, Method = "POST", Headers = {["Content-Type"] = "application/json"}, Body = body})
	if not ok then return false, tostringFn(response) end

	local status = type(response) == "table" and tonumberFn(response.StatusCode or response.status) or 0
	return status >= 200 and status < 300, status
end

function FarmRuntime.Webhook.send(state, kind, reason)
	if not FarmRuntime.Webhook.valid(state.cfg.url) then return false, "url" end

	local embed = FarmRuntime.Webhook.embed(state, kind, reason)
	local success, code = FarmRuntime.Webhook.post(state, {username = "Auto Farm Notify", avatar_url = (state.icons or FarmRuntime.Webhook.icons).mm2, embeds = {embed}})
	if success then
		state.sent += 1
		if kind ~= "kick" then
			local api = sharedFarmApi
			state.lastSess = api and api.getSession and api.getSession() or state.lastSess
		end
	end
	state.lastCode = code
	return success, code
end

function FarmRuntime.Webhook.onKick(state, reason)
	if not state.cfg.kick or not FarmRuntime.Webhook.valid(state.cfg.url) then return end

	local now = clock()
	if now - state.kickAt < 60 then return end
	state.kickAt = now
	FarmRuntime.Webhook.send(state, "kick", reason)
end

function FarmRuntime.Webhook.step(state)
	if not state.cfg.on or not FarmRuntime.Webhook.valid(state.cfg.url) then return end

	local environment = state.context.environment
	local api = sharedFarmApi
	local now = clock()
	if not (api and api.getEnabled and api.getEnabled()) then state.lastSent = now; return end
	if now - state.lastSent < state.cfg.every * 60 then return end

	state.lastSent = now
	FarmRuntime.Webhook.send(state, "report")
end

function FarmRuntime.Webhook.install(context)
	local environment = context.environment
	local now = clock()
	local state = {context = context, cfg = FarmRuntime.Webhook.load(context), lastSent = now, lastSess = 0, startAt = now, sent = 0, kickAt = 0}
	state.send = function(kind, reason) return FarmRuntime.Webhook.send(state, kind, reason) end
	state.onKick = function(reason) FarmRuntime.Webhook.onKick(state, reason) end
	sharedWebhook = state
	taskSpawn(function() FarmRuntime.Webhook.getIcons(state) end)
	taskSpawn(function()
		while not state.closed and context.isAlive() do
			taskWait(5)
			pcallFn(FarmRuntime.Webhook.step, state)
		end
	end)
	FarmRuntime.Webhook.controls(state)
	return state, function() state.closed = true end
end

function FarmRuntime.Webhook.controls(state, requestedSection)
	local cfg, environment = state.cfg, state.context.environment
	local owner = section(webhookTab, "Webhook")
	owner:AddInput("AF_WebhookURL", {
		Title = I18N.tr("Webhook URL"),
		Placeholder = "https://discord.com/api/webhooks/...",
		Default = cfg.url,
		Callback = function(value)
			cfg.url = tostringFn(value or ""):gsub("^%s+", ""):gsub("%s+$", "")
			FarmRuntime.Webhook.save(state)
		end,
	})
	toggle(owner, "WebhookStats", "Send Farm Stats", nil, cfg.on, function(value)
		cfg.on = value == true
		if cfg.on then state.lastSent = clock() end
		FarmRuntime.Webhook.save(state)
	end)
	slider(owner, "WebhookEvery", "Every", 1, 60, cfg.every, 0, " min", function(value)
		cfg.every = clamp(tonumberFn(value) or 10, 1, 60)
		FarmRuntime.Webhook.save(state)
	end)
	toggle(owner, "WebhookKick", "Disconnect Alert", nil, cfg.kick, function(value)
		cfg.kick = value == true
		FarmRuntime.Webhook.save(state)
	end)
	owner:AddDivider()
	button(owner, "Send Test", nil, function()
		taskSpawn(function()
			if not FarmRuntime.Webhook.valid(cfg.url) then
				notify("Invalid webhook URL", "error")
				return
			end
			local ok, code = FarmRuntime.Webhook.send(state, "test")
			notify(ok and "Sent" or string.format(I18N.tr("Send failed: %s"), tostringFn(code)), ok and "success" or "error")
		end)
	end)
end

local RoleFarm = {}

function RoleFarm.hold(context, state, value)
	value = not not value
	if value then state.acted = true end
	if state.holding == value then return end
	state.holding = value
	sharedRoleFarmHold = value or nil
end

function RoleFarm.mine(context)
	local ok, roles = pcallFn(context.roles)
	if not ok or type(roles) ~= "table" then return nil, {} end
	local role = roles[context.player.Name]
	if type(role) ~= "table" or not role.Role or role.Dead == true or role.Killed == true then return nil, roles end
	return tostringFn(role.Role), roles
end

function RoleFarm.who(context, roles, roleName)
	for name, role in roles do
		if type(role) ~= "table" or not role.Role or role.Dead == true or role.Killed == true
			or not tostringFn(role.Role):lower():find(roleName) then continue end
		local player = context.players:FindFirstChild(name)
		local character = player and player ~= context.player and player.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if humanoid and humanoid.Health > 0 then return player, character end
	end
	return nil, nil
end

function RoleFarm.lobby(context)
	local lobby = context.workspace:FindFirstChild("RegularLobby") or context.workspace:FindFirstChild("Lobby")
	if not lobby then return nil end
	local spawns = lobby:FindFirstChild("Spawns")
	local spawn = spawns and spawns:FindFirstChildWhichIsA("BasePart") or lobby:FindFirstChildWhichIsA("SpawnLocation", true)
	return spawn and spawn.CFrame + vec3(0, 4, 0) or nil
end

function RoleFarm.toLobby(context, state)
	local character = context.player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	local destination = RoleFarm.lobby(context)
	if not root or not destination then return false end
	if (root.Position - destination.Position).Magnitude < 300 then return true end
	pcallFn(function()
		root.AssemblyLinearVelocity, root.AssemblyAngularVelocity = V3_ZERO, V3_ZERO
		root.CFrame = destination
	end)
	state.lastTp = clock()
	return true
end

function RoleFarm.gun(context)
	local character = context.player.Character
	local gun = character and character:FindFirstChild("Gun")
	if gun then return gun, true end
	local backpack = context.player:FindFirstChildOfClass("Backpack")
	return backpack and backpack:FindFirstChild("Gun"), false

end

function RoleFarm.shoot(context, state, roles)
	local _, target = RoleFarm.who(context, roles, "murder")
	if not target then return false end
	local gun, equipped = RoleFarm.gun(context)
	if not gun then return false end
	if not equipped then
		local character = context.player.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if humanoid then pcallFn(function() humanoid:EquipTool(gun) end) end
		return true
	end
	state.target = target.Name
	local aim = rawgetFn(globals, "__skidafAimX")
	if type(aim) == "table" and aim.alive and type(aim.fireFor) == "function" then
		pcallFn(aim.fireFor, target, false, false)
		return true
	end
	if type(globals.__skidafShotMurder) == "function" then pcallFn(globals.__skidafShotMurder); return true end
	state.roleMotion = state.roleMotion or {}
	return FarmRuntime.shoot(context, state.roleMotion, target)
end

function RoleFarm.stabAll(context, roles)
	local environment, character = context.environment, context.player.Character
	local knife = character and character:FindFirstChild("Knife")
	if not knife then
		local backpack = context.player:FindFirstChildOfClass("Backpack")
		local stored = backpack and backpack:FindFirstChild("Knife")
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if stored and stored:IsA("Tool") and humanoid then pcallFn(function() humanoid:EquipTool(stored) end) end
		knife = character and character:FindFirstChild("Knife")
	end
	if not knife or not environment.firetouchinterest then return 0 end
	local handle = knife:FindFirstChild("Handle") or knife:FindFirstChildWhichIsA("BasePart")
	if not handle then return 0 end
	local count = 0
	for _, player in context.players:GetPlayers() do
		local role = player ~= context.player and roles[player.Name]
		if type(role) ~= "table" or role.Dead == true or role.Killed == true then continue end
		local target = player.Character
		local humanoid = target and target:FindFirstChildOfClass("Humanoid")
		if not humanoid or humanoid.Health <= 0 then continue end
		count += 1
		FarmRuntime.touchTarget(environment, handle, target)
	end
	if count > 0 then pcallFn(function() knife:Activate() end) end
	return count
end

function RoleFarm.touch(context, drop)
	local character, environment = context.player.Character, context.environment
	if not character or not drop or not environment.firetouchinterest then return end
	for _, part in character:GetChildren() do
		if not part:IsA("BasePart") then continue end
		pcallFn(function() environment.firetouchinterest(part, drop, 0); environment.firetouchinterest(part, drop, 1) end)
	end
end

function RoleFarm.grab(context, state)
	local drop = context.drops.findDrop()
	if not drop then return false end
	local function alive()
		local character = context.player.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		return humanoid and humanoid.Health > 0
	end
	local started = clock()
	while clock() - started < 0.6 and drop.Parent and not RoleFarm.gun(context) and alive() do
		RoleFarm.touch(context, drop)
		context.runService.Heartbeat:Wait()
	end
	if RoleFarm.gun(context) then return true end
	if not drop.Parent then return false end
	local character = context.player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart")
	if not root then return false end
	started = clock()
	while clock() - started < 1.2 and drop.Parent and not RoleFarm.gun(context) and alive() do
		pcallFn(function()
			root.AssemblyLinearVelocity = V3_ZERO
			root.CFrame = context.environment.CFrame.new(drop.Position + vec3(0, 2.5, 0))
		end)
		RoleFarm.touch(context, drop)
		context.runService.Heartbeat:Wait()
	end
	local picked = RoleFarm.gun(context) ~= nil
	RoleFarm.toLobby(context, state)
	return picked
end

function RoleFarm.count(context, state, roles)
	for name, role in roles do
		if name == context.player.Name or type(role) ~= "table" then continue end
		if role.Dead ~= true and role.Killed ~= true then state.seen[name] = true; continue end
		if not state.seen[name] then continue end
		state.seen[name] = nil
		if state.state == "Killing" or state.state == "Shooting" and state.target == name then state.kills += 1 end
	end
end

function RoleFarm.expInnocent(context, state, roles)
	if RoleFarm.gun(context) then
		RoleFarm.toLobby(context, state)
		state.state = "Shooting"
		RoleFarm.shoot(context, state, roles)
		return
	end
	local _, sheriff = RoleFarm.who(context, roles, "sheriff")
	if not sheriff then _, sheriff = RoleFarm.who(context, roles, "hero") end
	local now = clock()
	if sheriff and now >= state.flingWait and (state.flung[sheriff] or 0) < 4 then
		state.flung[sheriff] = (state.flung[sheriff] or 0) + 1
		state.state = "Flinging"
		local fling = sharedFlingDown
		local ok, result = false, nil
		if type(fling) == "function" then ok, result = pcallFn(fling, sheriff, 0.8, {home = RoleFarm.lobby(context)}) end
		state.flingWait = clock() + (ok and result == true and 2.5 or 0.5)
		RoleFarm.toLobby(context, state)
		return
	end
	if context.drops.findDrop() then state.state = "Picking Gun"; RoleFarm.grab(context, state); return end
	RoleFarm.toLobby(context, state)
	state.state = "Surviving"
end

function RoleFarm.step(context, state)
	local enabled = state.on
	if not (enabled.inno or enabled.sheriff or enabled.murder or enabled.exp) then
		state.state, state.role = "Off", nil
		RoleFarm.hold(context, state, false)
		return
	end
	local role, roles = RoleFarm.mine(context)
	state.role = role
	local character = context.player.Character
	local humanoid = character and character:FindFirstChildOfClass("Humanoid")
	if not role or not humanoid or humanoid.Health <= 0 then
		state.state = "Waiting"
		RoleFarm.hold(context, state, false)
		if not role then clear(state.seen) end
		return
	end
	RoleFarm.count(context, state, roles)
	local name = role:lower()
	if name:find("murder") and (enabled.murder or enabled.exp) then
		RoleFarm.hold(context, state, true)
		state.state = "Killing"
		RoleFarm.stabAll(context, roles)
		return
	end
	if name == "sheriff" and (enabled.sheriff or enabled.exp) or name == "hero" and enabled.exp then
		RoleFarm.hold(context, state, true)
		RoleFarm.toLobby(context, state)
		state.state = "Shooting"
		RoleFarm.shoot(context, state, roles)
		return
	end
	if name == "hero" and enabled.inno then
		RoleFarm.hold(context, state, true)
		RoleFarm.toLobby(context, state)
		state.state = "Surviving"
		return
	end
	if name ~= "hero" and not name:find("murder") and name ~= "sheriff" and enabled.exp then
		RoleFarm.hold(context, state, true)
		RoleFarm.expInnocent(context, state, roles)
		return
	end
	if name ~= "hero" and not name:find("murder") and name ~= "sheriff" and enabled.inno then
		RoleFarm.hold(context, state, true)
		RoleFarm.toLobby(context, state)
		state.state = "Surviving"
		return
	end
	RoleFarm.hold(context, state, false)
	state.state = "Waiting"
end

function RoleFarm.install(context)
	local environment, globals = context.environment, globals
	local state = {on = {inno = false, sheriff = false, murder = false, exp = false}, state = "Off", role = nil,
		log = {}, drops = {}, holding = false, acted = false, wins = 0, kills = 0, seen = {},
		flung = setmetatable({}, {__mode = "k"}), flingWait = 0, lastTp = 0, conns = {}}
	state.say = function(message)
		insert(state.log, string.format("%s %s", environment.os.date("%H:%M:%S"), tostringFn(message)))
		if #state.log > 40 then remove(state.log, 1) end
	end
	state.mine = function() return RoleFarm.mine(context) end
	state.hold = function(value) RoleFarm.hold(context, state, value) end
	state.step = function() return RoleFarm.step(context, state) end
	state.toLobby = function() return RoleFarm.toLobby(context, state) end
	state.gun = function() return RoleFarm.gun(context) end
	state.shoot = function(roles) return RoleFarm.shoot(context, state, roles) end
	state.stabAll = function(roles) return RoleFarm.stabAll(context, roles) end
	taskSpawn(function()
		while context.isAlive() do
			taskWait(0.1)
			local ok, message = pcallFn(RoleFarm.step, context, state)
			if not ok then pcallFn(state.say, "ERR " .. tostringFn(message)); taskWait(1) end
		end
		RoleFarm.hold(context, state, false)
	end)
	taskSpawn(function()
		local remotes = context.storage:WaitForChild("Remotes", 30)
		local gameplay = remotes and remotes:WaitForChild("Gameplay", 30)
		local victory = gameplay and gameplay:WaitForChild("VictoryScreen", 30)
		if not victory or not context.isAlive() then return end
		insert(state.conns, context.connect(victory.OnClientEvent, function(_, mode, winner)
			local sounds = rawgetFn(globals, "__skidafGameSounds")
			local winners = type(sounds) == "table" and sounds.WIN and sounds.WIN[tostringFn(mode)]
			if state.acted and ((winners and winners[tostringFn(winner)] == true) or tostringFn(winner) == context.player.Name) then state.wins += 1 end
			pcallFn(state.say, "END " .. tostringFn(mode) .. " " .. tostringFn(winner))
			state.acted = false
		end))
	end)
	local function stop()
		state.on.inno, state.on.sheriff, state.on.murder, state.on.exp = false, false, false, false
		RoleFarm.hold(context, state, false)
		for _, connection in state.conns do pcallFn(function() connection:Disconnect() end) end
		
	end
	return state, stop
end

function RoleFarm.controls(context, state)
	local environment = context.environment
	local rows = stats(roleTab, "Stats", {"Role", "Status", "Wins", "Kills", "Level", "Prestige"})
	local owner = section(roleTab, "Role Farm")
	for _, option in {{"Innocent Win Farm", "Inno", "inno"}, {"Sheriff Win Farm", "Sheriff", "sheriff"},
		{"Murderer Kill Farm", "Murder", "murder"}, {"EXP Farm", "Exp", "exp"}} do
		toggle(owner, option[2], option[1], nil, false, function(value) state.on[option[3]] = not not value end)
	end
	owner:AddDivider()
	local prestige = {on = false, last = 0, done = 0}
	state.prestige = prestige
	toggle(owner, "AutoPrestige", "Auto Prestige", nil, false, function(value) prestige.on = not not value end)
	local numerals = {[0] = "0", "I", "II", "III", "IV", "V", "VI", "VII", "VIII", "IX", "X"}
	local function level()
		if prestige.pd == nil then
			prestige.pd = false
			pcallFn(function()
				local modules = context.storage:WaitForChild("Modules", 5)
				prestige.lm = environment.require(modules:WaitForChild("LevelModule", 5))
				prestige.pd = environment.require(modules:WaitForChild("ProfileData", 5))
			end)
		end
		if not prestige.pd or not prestige.lm then return nil, nil end
		local ok, value = pcallFn(prestige.lm.GetLevel, prestige.pd.NewXP)
		return ok and tonumberFn(value) or nil, tonumberFn(prestige.pd.Prestige) or 0
	end
	taskSpawn(function()
		while context.isAlive() do
			taskWait(2)
			pcallFn(function()
				local current, rank = level()
				if not current then return end
				prestige.level, prestige.pres = current, rank
				if not prestige.on or current < 100 or rank >= 10 or clock() - prestige.last <= 15 then return end
				local remotes = context.storage:FindFirstChild("Remotes")
				local inventory = remotes and remotes:FindFirstChild("Inventory")
				local remote = inventory and inventory:FindFirstChild("Prestige")
				if not remote or not remote:IsA("RemoteEvent") then return end
				prestige.last = clock()
				remote:FireServer()
				prestige.done += 1
			end)
		end
	end)
	taskSpawn(function()
		while context.isAlive() do
			taskWait(0.4)
			pcallFn(function()
				setRow(rows.Role, state.role or "-")
				setRow(rows.Status, state.state)
				setRow(rows.Wins, state.wins)
				setRow(rows.Kills, state.kills)
				setRow(rows.Level, prestige.level or "-")
				setRow(rows.Prestige, prestige.pres and (numerals[prestige.pres] or tostringFn(prestige.pres)) or "-")
			end)
		end
	end)
end

local BoxFarm = {}
local BOX_CURRENCIES = {"SnowKey2026", "HalloweenKey2026", "Key", "SnowTokens2026", "Candies2026", "Coins"}
local BOX_LABELS = {SnowTokens2026 = "Snow Tokens", SnowKey2026 = "Minty Key", Candies2026 = "Candies",
	HalloweenKey2026 = "Halloween Key", Coins = "Coins", Key = "Key", Gems = "Gems"}

function BoxFarm.activeEvent(context, state)
	if state.eventChecked then return state.eventInfo end
	state.eventChecked = true
	pcallFn(function()
		local shared = context.storage:FindFirstChild("SharedServices")
		local svc = shared and shared:FindFirstChild("EventInfoService")
		local ev = svc and context.environment.require(svc):GetMainEvent()
		if type(ev) == "table" and ev.Status == "Started" and type(ev.EventStartInfo) == "table" then
			state.eventInfo = ev
		end
	end)
	return state.eventInfo
end

function BoxFarm.currencyOrder(context, state)
	local list, seen = {}, {}
	local function push(code)
		if type(code) == "string" and code ~= "" and not seen[code] then
			seen[code] = true
			insert(list, code)
		end
	end
	local ev = BoxFarm.activeEvent(context, state)
	if ev and ev.EventStartInfo then
		push(ev.EventStartInfo.KeyName)
		push(ev.EventStartInfo.CurrencyName)
	end
	for _, code in BOX_CURRENCIES do push(code) end
	return list
end

function BoxFarm.labelFor(context, state, code)
	if BOX_LABELS[code] then return BOX_LABELS[code] end
	local database = BoxFarm.data(context, state)
	local mat = database and database.Materials and database.Materials[code]
	if type(mat) == "table" and (mat.ItemName or mat.Name) then return tostringFn(mat.ItemName or mat.Name) end
	return tostringFn(code)
end

function BoxFarm.defaultBoxId(context, state)
	local boxes = BoxFarm.catalog(context, state)
	local ev = BoxFarm.activeEvent(context, state)
	local evBox = ev and ev.Title and (ev.Title .. "Box") or "Christmas2026Box"
	for _, box in boxes do if box.id == evBox then return box.id end end
	if boxes[1] then return boxes[1].id end
	return evBox
end

function BoxFarm.data(context, state)
	if not state.database then
		pcallFn(function()
			local database = context.storage:FindFirstChild("Database")
			state.database = context.environment.require(database:FindFirstChild("Sync"))
		end)
	end
	if not state.profile then
		pcallFn(function()
			local modules = context.storage:FindFirstChild("Modules")
			state.profile = context.environment.require(modules:FindFirstChild("ProfileData"))
		end)
	end
	return state.database, state.profile
end

function BoxFarm.catalog(context, state)
	local database = BoxFarm.data(context, state)
	if state.catalogCache and state.catalogCacheDb == database then return state.catalogCache end
	local boxes = {}
	if not database then return boxes end
	for id, item in database.NewShop or {} do
		if type(item) ~= "table" or item.Type ~= "MysteryBox" or type(item.Price) ~= "table" or item.Price.Robux ~= nil or next(item.Price) == nil then continue end
		local description = database.MysteryBox and database.MysteryBox[id]
		insert(boxes, {id = id, name = tostringFn(description and (description.ItemName or description.Name) or id),
			price = item.Price, order = tonumberFn(item.LayoutOrder) or 999})
	end
	if #boxes == 0 then
		for id, item in database.Shop and database.Shop.Weapons or {} do
			local description = database.MysteryBox and database.MysteryBox[id]
			if not description or type(item) ~= "table" or type(item.Price) ~= "table" or item.Price.Robux ~= nil then continue end
			insert(boxes, {id = id, name = tostringFn(description.ItemName or description.Name or id), price = item.Price, order = 999})
		end
	end
	table.sort(boxes, function(first, second)
		if first.order ~= second.order then return first.order < second.order end
		return first.name < second.name
	end)
	state.catalogCache, state.catalogCacheDb = boxes, database
	return boxes
end

function BoxFarm.balance(context, state, currency)
	local _, profile = BoxFarm.data(context, state)
	if not profile then return 0 end
	local value
	pcallFn(function() value = profile[currency] end)
	if type(value) ~= "number" then pcallFn(function() value = profile.Materials.Owned[currency] end) end
	if type(value) ~= "number" then pcallFn(function() value = profile.Weapons.Owned[currency] end) end
	return tonumberFn(value) or 0
end

function BoxFarm.currency(context, state, box)
	if not box then return nil end
	local selected = context.configuration.boxes.cur
	if selected ~= "Auto" then
		local price = box.price[selected]
		if price and BoxFarm.balance(context, state, selected) >= price then return selected, price end
		return nil, price, selected
	end
	local first, bestNonZero
	for _, currency in BoxFarm.currencyOrder(context, state) do
		local price = box.price[currency]
		if not price then continue end
		first = first or currency
		local bal = BoxFarm.balance(context, state, currency)
		if bal > 0 and not bestNonZero then bestNonZero = currency end
		if bal >= price then return currency, price end
	end
	for currency, price in box.price do
		if currency == "Robux" or type(price) ~= "number" then continue end
		first = first or currency
		local bal = BoxFarm.balance(context, state, currency)
		if bal > 0 and not bestNonZero then bestNonZero = currency end
		if bal >= price then return currency, price end
	end
	return nil, nil, bestNonZero or first
end

function BoxFarm.find(context, state, id)
	for _, box in BoxFarm.catalog(context, state) do if box.id == id then return box end end
	return nil
end

function BoxFarm.open(context, state)
	local settings = context.configuration.boxes
	local box = BoxFarm.find(context, state, settings.id)
	if not box then state.state = "Off"; return false end
	local currency = BoxFarm.currency(context, state, box)
	if not currency then state.state = "Not enough"; return false end
	state.state = "Opening"
	local remotes = context.storage:FindFirstChild("Remotes")
	local shop = remotes and remotes:FindFirstChild("Shop")
	local open = shop and shop:FindFirstChild("OpenCrate")
	if not open then state.state = "Off"; return false end
	local ok, reward = pcallFn(function() return open:InvokeServer(box.id, "MysteryBox", currency) end)
	if not ok or not reward then state.state = "Not enough"; return false end
	state.opened, state.last = state.opened + 1, reward
	local database = BoxFarm.data(context, state)
	local weapon = database and database.Weapons and database.Weapons[reward]
	state.lastName, state.lastRarity = tostringFn(weapon and (weapon.ItemName or weapon.Name) or reward), weapon and weapon.Rarity or nil
	if settings.anim then
		pcallFn(function()
			local controller = shop:FindFirstChild("BoxController")
			if controller then
				controller:Fire({{MysteryBoxId = box.id, RewardedItemId = reward}})
				return
			end
			local clientServices = context.storage:FindFirstChild("ClientServices")
			local svc = clientServices and clientServices:FindFirstChild("MysteryBoxService")
			if svc then context.environment.require(svc):PlayOpeningAnimation({{MysteryBoxId = box.id, RewardedItemId = reward}}) end
		end)
	end
	local rare = {Legendary = true, Godly = true, Ancient = true, Unique = true, Vintage = true, Chroma = true}
	if state.lastRarity and rare[tostringFn(state.lastRarity)] then
		pcallFn(function()
			notify(tostringFn(state.lastRarity) .. ": " .. state.lastName, "success")
		end)
	end
	return true
end

function BoxFarm.install(context)
	local settings, environment = context.configuration, context.environment
	settings.boxes = type(settings.boxes) == "table" and settings.boxes or {}
	local state = {on = false, opened = 0, state = "Off", busy = false}
	local defaultBox = BoxFarm.defaultBoxId(context, state)
	if type(settings.boxes.id) ~= "string" or not BoxFarm.find(context, state, settings.boxes.id) then
		settings.boxes.id = defaultBox
	end
	local ev = BoxFarm.activeEvent(context, state)
	if type(settings.boxes.cur) ~= "string"
		or (ev and ev.Title == "Christmas2026" and (settings.boxes.cur == "Candies2026" or settings.boxes.cur == "HalloweenKey2026")) then
		settings.boxes.cur = "Auto"
	end
	if tonumberFn(settings.boxes.delay) == nil then settings.boxes.delay = 1 end
	state.openOnce = function() return BoxFarm.open(context, state) end
	state.catalog = function() return BoxFarm.catalog(context, state) end
	state.currencyFor = function(boxId)
		local b = BoxFarm.find(context, state, boxId or settings.boxes.id)
		return BoxFarm.currency(context, state, b)
	end
	taskSpawn(function()
		while context.isAlive() do
			if state.on and not state.busy then
				state.busy = true
				local ok, opened = pcallFn(BoxFarm.open, context, state)
				state.busy = false
				taskWait(ok and opened and clamp(tonumberFn(settings.boxes.delay) or 1, 0.5, 10) or 2.5)
				continue
			end
			if not state.on and not state.busy then state.state = "Off" end
			taskWait(0.3)
		end
	end)
	return state, function() state.on = false end
end

function BoxFarm.controls(context, state)
	local settings, environment = context.configuration.boxes, context.environment
	local rows = stats(boxTab, "Stats", {"Opened", "Status", "Balance", "Last Drop"})
	local owner = section(boxTab, "Boxes")
	local options, seenNames = {}, {}
	for _, box in BoxFarm.catalog(context, state) do
		local label = box.name
		if seenNames[label] then label = label .. " (" .. box.id .. ")" end
		seenNames[label] = true
		options[#options + 1] = {code = box.id, label = label}
	end
	if #options == 0 then options[1] = {code = "Christmas2026Box", label = "Christmas Box '26"} end
	dropdown(owner, "Box", "Box", options, settings.id, function(value)
		if type(value) == "string" then store(settings, "id", value) end
	end)
	local payOptions, seenPay = {{code = "Auto", label = "Auto"}}, {Auto = true}
	local function addPay(code)
		if type(code) ~= "string" or code == "" or seenPay[code] then return end
		seenPay[code] = true
		payOptions[#payOptions + 1] = {code = code, label = BoxFarm.labelFor(context, state, code)}
	end
	local ev = BoxFarm.activeEvent(context, state)
	if ev and ev.EventStartInfo then
		addPay(ev.EventStartInfo.CurrencyName)
		addPay(ev.EventStartInfo.KeyName)
	end
	for _, code in {"SnowTokens2026", "SnowKey2026", "Coins", "Key", "Gems"} do addPay(code) end
	dropdown(owner, "PayWith", "Pay With", payOptions, settings.cur, function(value)
		if type(value) == "string" then store(settings, "cur", value) end
	end)
	owner:AddDivider()
	slider(owner, "OpenDelay", "Open Delay", 0.5, 5, clamp(tonumberFn(settings.delay) or 1, 0.5, 5), 1, " s", function(value)
		store(settings, "delay", value)
	end)
	toggle(owner, "BoxAnim", "Show Animation", nil, settings.anim == true, function(value)
		store(settings, "anim", not not value)
	end)
	toggle(owner, "AutoOpen", "Auto Open", nil, false, function(value) state.on = not not value end)
	button(owner, "Open Once", nil, function()
		if state.busy then return end
		taskSpawn(function()
			state.busy = true
			pcallFn(BoxFarm.open, context, state)
			state.busy = false
		end)
	end)
	taskSpawn(function()
		while context.isAlive() do
			taskWait(0.5)
			pcallFn(function()
				local box = BoxFarm.find(context, state, settings.id)
				local currency, _, fallback = BoxFarm.currency(context, state, box)
				currency = currency or fallback
				local balance = currency and tostringFn(floor(BoxFarm.balance(context, state, currency))) .. " "
					.. BoxFarm.labelFor(context, state, currency) or "-"
				setRow(rows.Opened, state.opened)
				setRow(rows.Status, state.state)
				setRow(rows.Balance, balance)
				setRow(rows["Last Drop"], state.lastName)
			end)
		end
	end)
end

local EventFarm = {}

function EventFarm.counted(category)
	return category == "Weapons" or category == "Pets" or category == "Materials"
end

function EventFarm.owned(owned, category, id)
	if EventFarm.counted(category) then return tonumberFn(owned[id]) or 0 end
	return find(owned, id) and 1 or 0
end

function EventFarm.collectCatalog(event, sync)
	local info = event and event.EventStartInfo or {}
	local found, result = {}, {}
	local function add(category, id, data)
		if category == "Item" then category = "Weapons" end
		if category ~= "Weapons" and category ~= "Effects" and category ~= "Toys" and category ~= "Pets" then return end
		if type(id) ~= "string" then return end
		data = data or (sync[category] or {})[id]
		if type(data) ~= "table" or found[category .. ":" .. id] then return end
		found[category .. ":" .. id] = true
		insert(result, {id = id, category = category, name = data.ItemName or data.Name or id, info = data})
	end
	for category, items in pairs(info.Items or {}) do
		for id, data in pairs(items) do add(category, id, data) end
	end
	local seen = {}
	local function walk(value, depth)
		if type(value) ~= "table" or depth > 12 or seen[value] then return end
		seen[value] = true
		if value.ItemType and value.ItemID then add(value.ItemType, value.ItemID) end
		if value.RewardType and value.RewardID then add(value.RewardType, value.RewardID) end
		for _, child in pairs(value) do if type(child) == "table" then walk(child, depth + 1) end end
	end
	walk(info, 0)
	if info.Gifting and type(info.Gifting.RewardID) == "string" then add("Weapons", info.Gifting.RewardID) end
	for _, category in {"Weapons", "Effects", "Toys", "Pets"} do
		for id, data in pairs(sync[category] or {}) do
			if type(data) == "table" and event and event.Name and event.Year and data.Event == event.Name and tostringFn(data.Year) == tostringFn(event.Year) then
				add(category, id, data)
			end
		end
	end
	table.sort(result, function(a, b) return a.id < b.id end)
	return result
end

function EventFarm.install(context)
	local environment, storage = context.environment, context.storage
	local state = {esp = false, records = {}, highlights = {}, pendingWrites = {}, catalog = {}, event = nil}

	pcallFn(function()
		local shared = storage:FindFirstChild("SharedServices")
		local evSvc = shared and shared:FindFirstChild("EventInfoService")
		if evSvc then state.event = environment.require(evSvc):GetMainEvent() end
		local db = storage:FindFirstChild("Database")
		if db and db:FindFirstChild("Sync") then state.sync = environment.require(db.Sync) end
		local mods = storage:FindFirstChild("Modules")
		if mods and mods:FindFirstChild("ProfileData") then state.profile = environment.require(mods.ProfileData) end
		local cs = storage:FindFirstChild("ClientServices")
		if cs and cs:FindFirstChild("ItemPopupService") then state.popup = environment.require(cs.ItemPopupService) end
		if cs and cs:FindFirstChild("MysteryBoxService") then state.boxSvc = environment.require(cs.MysteryBoxService) end
		local remotes = storage:FindFirstChild("Remotes")
		local inv = remotes and remotes:FindFirstChild("Inventory")
		state.change = inv and inv:FindFirstChild("ChangeInventoryItem")
		state.invChanged = inv and inv:FindFirstChild("InventoryDataChanged")
		state.profileUpdate = inv and inv:FindFirstChild("ChangeProfileData")
		state.updateClient = storage:FindFirstChild("UpdateDataClient")
		if state.event and state.sync then state.catalog = EventFarm.collectCatalog(state.event, state.sync) end
	end)

	local function relinquish(category, id)
		for key, rec in pairs(state.records) do
			if (category == nil or rec.category == category) and (id == nil or rec.id == id) then state.records[key] = nil end
		end
	end

	if state.change then
		context.connect(state.change.OnClientEvent, function(category, id)
			local key = tostringFn(category) .. ":" .. tostringFn(id)
			local pending = state.pendingWrites[key] or 0
			if pending > 0 then
				state.pendingWrites[key] = pending > 1 and (pending - 1) or nil
				return
			end
			relinquish(category, id)
		end)
	end
	if state.profileUpdate then
		context.connect(state.profileUpdate.OnClientEvent, function()
			relinquish()
		end)
	end

	local function writeInv(category, id, amount)
		if not state.change or type(environment.firesignal) ~= "function" then return false, "signals unavailable" end
		local key = tostringFn(category) .. ":" .. tostringFn(id)
		state.pendingWrites[key] = (state.pendingWrites[key] or 0) + 1
		local ok, err = pcallFn(environment.firesignal, state.change.OnClientEvent, category, id, amount)
		if not ok then
			local left = (state.pendingWrites[key] or 1) - 1
			state.pendingWrites[key] = left > 0 and left or nil
		else
			taskDelay(1, function()
				local left = (state.pendingWrites[key] or 0) - 1
				state.pendingWrites[key] = left > 0 and left or nil
			end)
		end
		return ok, err
	end

	state.addVisual = function(category, id, amount, showPopup)
		amount = clamp(floor(tonumberFn(amount) or 1), 1, 1000000)
		local db = state.sync and state.sync[category]
		if not (db and db[id]) then return false, "item unavailable: " .. tostringFn(id) end
		local own = state.profile and state.profile[category] and state.profile[category].Owned
		if type(own) ~= "table" then return false, "inventory unavailable" end
		local key = category .. ":" .. id
		local counted = EventFarm.counted(category)
		local previous
		if counted then previous = own[id] else previous = EventFarm.owned(own, category, id) end
		if not counted and previous > 0 then return true end
		local rec = state.records[key]
		if not rec or previous ~= rec.applied then
			rec = {category = category, id = id, original = previous}
			state.records[key] = rec
		end
		local total = counted and math.min((tonumberFn(previous) or 0) + amount, 1000000) or 1
		rec.added = not counted and previous == 0
		rec.emoteAdded = category == "Toys" and state.profile.Emotes and not find(state.profile.Emotes.Owned, id)
		local ok, err = writeInv(category, id, total)
		if not ok then return false, err end
		if EventFarm.owned(own, category, id) ~= total then return false, "not applied" end
		rec.applied = total
		if showPopup and state.popup then pcallFn(function() state.popup:AddNewItem(id, category, amount) end) end
		return true
	end

	state.restoreVisuals = function()
		for _, rec in pairs(state.records) do
			local own = state.profile and state.profile[rec.category] and state.profile[rec.category].Owned
			if own and EventFarm.counted(rec.category) and own[rec.id] == rec.applied then
				writeInv(rec.category, rec.id, rec.original)
			elseif own and not EventFarm.counted(rec.category) and rec.added then
				local idx = find(own, rec.id)
				if idx then remove(own, idx) end
				if rec.emoteAdded and state.profile.Emotes and state.profile.Emotes.Owned then
					local eidx = find(state.profile.Emotes.Owned, rec.id)
					if eidx then remove(state.profile.Emotes.Owned, eidx) end
				end
				if state.invChanged then pcallFn(function() state.invChanged:Fire(rec.category, rec.id, nil) end) end
				if state.updateClient then pcallFn(function() state.updateClient:Fire(false, state.profile) end) end
			end
		end
		clear(state.records)
	end

	local function clearHighlights()
		for coin, h in pairs(state.highlights) do
			if h and h.Parent then pcallFn(function() h:Destroy() end) end
			state.highlights[coin] = nil
		end
	end

	state.setEsp = function(value)
		state.esp = not not value
		if not state.esp then clearHighlights() end
	end

	context.connect(context.collection:GetInstanceRemovedSignal("CoinVisual"), function(coin)
		local h = state.highlights[coin]
		if h then pcallFn(function() h:Destroy() end); state.highlights[coin] = nil end
	end)

	taskSpawn(function()
		while context.isAlive() do
			taskWait(0.8)
			if not state.esp then continue end
			pcallFn(function()
				for _, coin in ipairs(context.collection:GetTagged("CoinVisual")) do
					local active = coin:IsA("BasePart") and coin.Parent and not coin:GetAttribute("Collected")
						and not coin:GetAttribute("Delete") and not coin:GetAttribute("RoundEnd")
						and coin:GetAttribute("CoinID") == "SnowToken"
					if active then
						if not state.highlights[coin] then
							local h = instNew("Highlight")
							h.Name = "skidafSnowTokenESP"
							h.Adornee = coin
							h.FillColor = environment.Color3.fromRGB(80, 198, 255)
							h.FillTransparency = 0.42
							h.OutlineColor = environment.Color3.fromRGB(235, 250, 255)
							h.Parent = coin
							state.highlights[coin] = h
						end
					elseif state.highlights[coin] then
						pcallFn(function() state.highlights[coin]:Destroy() end)
						state.highlights[coin] = nil
					end
				end
			end)
		end
	end)

	return state, function()
		state.esp = false
		clearHighlights()
		pcallFn(state.restoreVisuals)
	end
end

function EventFarm.controls(context, state)
	local environment = context.environment
	local main = section(eventTab, "Christmas 2026")
	local rows = stats(eventTab, "Event Stats", {"Snow Tokens", "Minty Key", "Pass Tier", "Gifts Given"})
	local function openNative(name)
		pcallFn(function()
			local mods = context.storage:FindFirstChild("Modules")
			local ws = mods and mods:FindFirstChild("WindowService")
			if ws then environment.require(ws):ToggleFrame(name) end
		end)
	end
	toggle(main, "HighlightTokens", "Highlight Snow Tokens", nil, false, state.setEsp)
	main:AddDivider()
	button(main, "Open Christmas Event", nil, function() openNative("CurrentEvent") end)
	button(main, "Open Inventory", nil, function() openNative("Inventory") end)
	local visuals = section(eventTab, "Christmas Visuals")
	button(visuals, "Spawn All Christmas 2026 Items", nil, function()
		taskSpawn(function()
			local count = 0
			for _, item in ipairs(state.catalog) do
				if not context.isAlive() then break end
				if state.addVisual(item.category, item.id, 1, false) then count += 1 end
				taskWait()
			end
			notify(string.format(I18N.tr("Spawned %s Christmas 2026 items (local)"), tostringFn(count)), "success")
		end)
	end)
	button(visuals, "Spawn Sugar Bundle", nil, function()
		for _, entry in {{"Weapons", "Frosting"}, {"Weapons", "Icing"}, {"Effects", "Heartfelt26"}} do
			state.addVisual(entry[1], entry[2], 1, true)
		end
		notify("Sugar Bundle spawned (local)", "success")
	end)
	button(visuals, "Spawn Peppermint Craft Set", nil, function()
		for _, id in {"Lollipop", "Gingerspray", "MintHammer", "MintHammerChroma"} do
			state.addVisual("Weapons", id, 1, true)
		end
		notify("Peppermint Craft Set spawned (local)", "success")
	end)
	button(visuals, "Spawn Leaderboard Trophies (8)", nil, function()
		local count = 0
		for _, item in ipairs(state.catalog) do
			if item.info and item.info.Rarity == "Unique" and state.addVisual(item.category, item.id, 1, false) then count += 1 end
		end
		notify(string.format(I18N.tr("Spawned %s trophies (local)"), tostringFn(count)), "success")
	end)
	button(visuals, "Spawn Cookiegun + Chroma", nil, function()
		state.addVisual("Weapons", "CookieGun", 1, true)
		state.addVisual("Weapons", "CookieGunChroma", 1, true)
		notify("Cookiegun set spawned (local)", "success")
	end)
	button(visuals, "Preview Christmas Box '26 (Lollipop)", nil, function()
		if not state.boxSvc then return end
		taskSpawn(function()
			local ok = pcallFn(function()
				state.boxSvc:PlayOpeningAnimation({{MysteryBoxId = "Christmas2026Box", RewardedItemId = "Lollipop"}})
			end)
			if ok and context.isAlive() then state.addVisual("Weapons", "Lollipop", 1, true) end
		end)
	end)
	button(visuals, "Restore Local Event Items", nil, function()
		state.restoreVisuals()
		notify("Local Christmas items restored", "info")
	end)
	visuals:AddDivider()
	taskSpawn(function()
		while context.isAlive() do
			taskWait(0.8)
			pcallFn(function()
				local ev = state.event
				local info = ev and ev.EventStartInfo or {}
				local curId = info.CurrencyName or "SnowTokens2026"
				local keyId = info.KeyName or "SnowKey2026"
				local owned = state.profile and state.profile.Materials and state.profile.Materials.Owned or {}
				local evProf = state.profile and ev and state.profile[ev.Title] or {}
				local totalTiers = info.BattlePass and info.BattlePass.TotalTiers or 30
				local reqGifts = info.Gifting and info.Gifting.RewardRequiredAmount or 100
				setRow(rows["Snow Tokens"], floor(tonumberFn(owned[curId]) or 0))
				setRow(rows["Minty Key"], floor(tonumberFn(owned[keyId]) or 0))
				setRow(rows["Pass Tier"], tostringFn(evProf.CurrentTier or 1) .. "/" .. tostringFn(totalTiers))
				setRow(rows["Gifts Given"], tostringFn(evProf.GiftsGiven or 0) .. "/" .. tostringFn(reqGifts))
			end)
		end
	end)
end

function FarmRuntime.controls(context, api)
	local settings, environment = context.configuration.farm, context.environment
	local rows = stats(coinTab, "Stats", {"Session", "Coins / day", "Bag", "Snow Tokens", "Total", "Status"})
	local main = section(coinTab, "Auto Farm")
	toggle(main, "Enabled", "Auto Farm", "Collects coins automatically while active.", false, api.setEnabled)
	main:AddDivider()
	local owner = section(coinTab, "Auto Farm Configurations")
	dropdown(owner, "Method", "Farm Method", {
		{code = "Under Map", label = "Under Map"},
		{code = "Teleport", label = "Teleport"},
		{code = "Fast", label = "Fast"},
	}, settings.method or "Under Map", function(value)
		if value == "Under Map" or value == "Teleport" or value == "Fast" then store(settings, "method", value) end
	end)
	dropdown(owner, "CoinFilter", "Coin Filter", {
		{code = "All", label = "All Coins"},
		{code = "SnowToken", label = "Snow Tokens"},
		{code = "Coin", label = "Regular Coins"},
	}, api.getCoinFilter(), function(value) api.setCoinFilter(value) end)
	owner:AddDivider()
	for _, option in {{"Farm Speed", "Speed", "speed", 8, 22, 21},
		{"Teleport Speed", "TpSpeed", "tpSpeed", 10, 26, 25},
		{"Fast Speed", "FastSpeed", "fastSpeed", 8, 24, 24}} do
		slider(owner, option[2], option[1], option[4], option[5],
			clamp(tonumberFn(settings[option[3]]) or option[6], option[4], option[5]), 0, "",
			function(value) store(settings, option[3], value) end)
	end
	owner:AddDivider()
	toggle(owner, "Rejoin", "Auto Rejoin on Kick", nil, settings.rejoin == true, function(value)
		store(settings, "rejoin", not not value)
	end)
	for _, option in {{"Pick Up Gun", "PickGun", "pickGun"},
		{"Auto Shoot Murderer on full bag (Sheriff)", "ShootFull", "shootOnFull"},
		{"Auto-Respawn on full bag", "Respawn", "respawnOnFull"},
		{"Avoid Murderer", "Avoid", "avoidMurder"},
		{"Kill all on full bag (murder role)", "KillAura", "killAura"}} do
		toggle(owner, option[2], option[1], nil, api["get" .. option[2]]() == true, api["set" .. option[2]])
	end
	owner:AddDivider()
	toggle(owner, "FlingDone", "Auto Fling Murderer when Done", nil,
		api.getFlingDone() == true, api.setFlingDone)
	toggle(owner, "Piercer", "Piercer Bullet when Blocked", "Silent aim bullet spawns past walls at the murderer.",
		api.getPiercer() == true, api.setPiercer)
	owner:AddDivider()
	toggle(owner, "Disable3D", "Disable 3D Rendering when Farming", nil,
		api.getDisable3D() == true, api.setDisable3D)
	toggle(owner, "CapFps", "Cap FPS when Farming", nil,
		api.getCapFps() == true, api.setCapFps)
	slider(owner, "FpsCap", "FPS Cap", 5, 120, api.getFpsCap(), 0, " fps", function(value) api.setFpsCap(value) end)
	owner:AddDivider()
	for _, option in {{"Zombies: shoot as Survivor", "ZShoot", "zShoot"},
		{"Zombies: Kill All as Zombie", "ZKill", "zKill"},
		{"Zombies: fling gun holders after reset", "ZFling", "zFling"}} do
		toggle(owner, option[2], option[1], nil, settings[option[3]] == true, function(value)
			store(settings, option[3], not not value)
		end)
	end
	local function format(value)
		value = floor(value)
		if value >= 1000000 then return string.format("%.1fm", value / 1000000) end
		if value >= 1000 then return string.format("%.1fk", value / 1000) end
		return tostringFn(value)
	end
	taskSpawn(function()
		local labels = {waiting = "Waiting", farming = "Farming", spectating = "Spectating", full = "Full bag"}
		local profileRef, curId
		pcallFn(function()
			local modules = context.storage:FindFirstChild("Modules")
			if modules and modules:FindFirstChild("ProfileData") then profileRef = environment.require(modules.ProfileData) end
			local shared = context.storage:FindFirstChild("SharedServices")
			local evSvc = shared and shared:FindFirstChild("EventInfoService")
			local ev = evSvc and environment.require(evSvc):GetMainEvent()
			curId = ev and ev.EventStartInfo and ev.EventStartInfo.CurrencyName or "SnowTokens2026"
		end)
		curId = curId or "SnowTokens2026"
		while context.isAlive() do
			taskWait(0.4)
			pcallFn(function()
				local bagNow, bagMax = api.getBag()
				local snowBal = profileRef and profileRef.Materials and profileRef.Materials.Owned and tonumberFn(profileRef.Materials.Owned[curId]) or 0
				local status = api.getStatus()
				setRow(rows.Session, format(api.getSession()))
				setRow(rows["Coins / day"], format(api.getRate() * 1440))
				setRow(rows.Bag, tostringFn(bagNow) .. "/" .. tostringFn(bagMax))
				setRow(rows["Snow Tokens"], format(snowBal))
				setRow(rows.Total, format(api.getTotal()))
				setRow(rows.Status, labels[status] or status)
			end)
		end
	end)
end

local ServerIdentity = {}

ServerIdentity.MapVote = {}

ServerIdentity.MapVote.maps = {
	{key = "bank2", name = "Bank 2", icon = "rbxassetid://3214475169"},
	{key = "biolab", name = "Bio Lab", icon = "rbxassetid://3214475802"},
	{key = "factory", name = "Factory", icon = "rbxassetid://3214476069"},
	{key = "hospital3", name = "Hospital 3", icon = "rbxassetid://3214476562"},
	{key = "hotel2", name = "Hotel 2", icon = "rbxassetid://3214477063"},
	{key = "house2", name = "House 2", icon = "rbxassetid://3214477411"},
	{key = "mansion2", name = "Mansion 2", icon = "rbxassetid://3214477676"},
	{key = "milbase", name = "Mil Base", icon = "rbxassetid://3214477899"},
	{key = "office3", name = "Office 3", icon = "rbxassetid://3214478924"},
	{key = "policestation", name = "Police Station", icon = "rbxassetid://3214479176"},
	{key = "researchfacility", name = "Research Facility", icon = "rbxassetid://4751350477"},
	{key = "workplace", name = "Workplace", icon = "rbxassetid://3214479481"},
}

function ServerIdentity.MapVote.key(name)
	return (string.lower(tostring(name or "")):gsub("[^%w]", ""))
end

function ServerIdentity.MapVote.create(context)
	local vote = context.configuration.vote
	if type(vote) ~= "table" then
		vote = {}
		context.configuration.vote = vote
	end
	if type(vote.count) ~= "number" then vote.count = 10 end
	if vote.panel == nil then vote.panel = true end
	if vote.silent == nil then vote.silent = true end
	if type(vote.icons) ~= "table" then vote.icons = {} end
	if type(vote.extra) ~= "table" then vote.extra = {} end
	if type(vote.off) ~= "table" then vote.off = {} end
	if vote.auto == nil then vote.auto = false end
	if type(vote.fallback) ~= "string" then vote.fallback = "skip" end

	local state = {context = context, cfg = vote, busy = false, stop = false, done = 0, want = 0,
		status = "", sel = 1, log = {}, maps = {}, mapList = {}, iconCandidates = {}}
	for _, map in ServerIdentity.MapVote.maps do
		state.maps[map.key] = map
		table.insert(state.mapList, map)
	end
	for key, extra in vote.extra do
		if type(extra) ~= "table" or state.maps[key] then continue end
		local map = {key = key, name = tostring(extra.n or key), icon = extra.i}
		state.maps[key] = map
		table.insert(state.mapList, map)
	end
	local order, seen = {}, {}
	for _, key in type(vote.order) == "table" and vote.order or {} do
		if not state.maps[key] or seen[key] then continue end
		seen[key] = true
		table.insert(order, key)
	end
	for _, map in state.mapList do
		if seen[map.key] then continue end
		seen[map.key] = true
		table.insert(order, map.key)
	end
	vote.order = order
	for key, icon in vote.icons do
		if state.maps[key] and state.maps[key].icon or type(icon) ~= "string" then
			vote.icons[key] = nil
			continue
		end
		if ServerIdentity.MapVote.keyForIcon(state, icon, key) then vote.icons[key] = nil end
	end
	return state
end

function ServerIdentity.MapVote.icon(state, key)
	local map = state.maps[key]
	local icon = map and map.icon or state.cfg.icons[key]
	return type(icon) == "string" and icon ~= "" and icon or nil
end

function ServerIdentity.MapVote.keyForIcon(state, icon, except)
	for _, map in state.mapList do
		if map.key ~= except and ServerIdentity.MapVote.icon(state, map.key) == icon then return map.key end
	end
	return nil
end

function ServerIdentity.MapVote.pads(workspace)
	local lobby = workspace:FindFirstChild("RegularLobby")
	local pads = lobby and lobby:FindFirstChild("VotePads")
	if pads and lobby:FindFirstChild("VotePad1") then return lobby, pads end
	for _, model in workspace:GetChildren() do
		if not model:IsA("Model") then continue end
		local folder = model:FindFirstChild("VotePads")
		if not folder then continue end
		if model:FindFirstChild("VotePad1") then return model, folder end
		if folder:FindFirstChild("VotePad1") then return folder, folder end
	end
	return nil
end

function ServerIdentity.MapVote.readPad(state, index)
	local cache = state.padCache
	if not cache or not cache.parent or not cache.parent.Parent then
		local parent, detectors = ServerIdentity.MapVote.pads(state.context.workspace)
		if not parent then return nil end
		cache = {parent = parent, detectors = detectors, pads = {}}
		state.padCache = cache
	end
	local padCache = cache.pads[index]
	local pad = padCache and padCache.pad or cache.parent:FindFirstChild("VotePad" .. index)
	local detector = padCache and padCache.detector
		or cache.detectors and cache.detectors:FindFirstChild("Detector" .. index)
		or pad and pad:FindFirstChild("Pad")
	if not pad or not detector then return nil end
	if not padCache or padCache.pad ~= pad or padCache.detector ~= detector then
		padCache = {pad = pad, detector = detector}
		pcall(function()
			local container = pad.VoteInfoGui.Container
			padCache.nameLabel, padCache.votesLabel = container.MapName, container.Votes
		end)
		pcall(function()
			padCache.iconImage = pad.MapInfoGui.MapIcon
			padCache.modeLabel = pad.MapInfoGui.GameMode
		end)
		cache.pads[index] = padCache
	end
	local result = {index = index, detector = detector, name = "", mode = "", votes = 0, icon = ""}
	pcall(function()
		if padCache.nameLabel then result.name = padCache.nameLabel.Text end
		if padCache.votesLabel then result.votes = tonumber(padCache.votesLabel.Text:match("%d+")) or 0 end
	end)
	pcall(function()
		if padCache.iconImage then result.icon = padCache.iconImage.Image end
		if padCache.modeLabel then result.mode = padCache.modeLabel.Text end
	end)
	result.active = result.icon ~= ""
	return result
end
function ServerIdentity.MapVote.choose(state, pads)
	local vote = state.cfg
	local ranks, rank = {}, 0
	for _, key in vote.order do
		if vote.off[key] == true then continue end
		rank += 1
		ranks[key] = rank
	end
	local chosen, bestRank
	for index = 1, 3 do
		local pad = pads[index]
		if not pad or not pad.active then continue end
		local key = ServerIdentity.MapVote.keyForIcon(state, pad.icon) or ServerIdentity.MapVote.key(pad.name)
		local currentRank = ranks[key]
		if currentRank and (not bestRank or currentRank < bestRank) then chosen, bestRank = index, currentRank end
	end
	if chosen then return chosen end
	if vote.fallback == "first" then
		for index = 1, 3 do if pads[index] and pads[index].active then return index end end
	end
	if vote.fallback == "leading" then
		local bestVotes
		for index = 1, 3 do
			local pad = pads[index]
			if not pad or not pad.active then continue end
			if bestVotes == nil or pad.votes > bestVotes then chosen, bestVotes = index, pad.votes end
		end
	end
	return chosen
end

function ServerIdentity.MapVote.discover(state, name, icon, now)
	local vote = state.cfg
	local key = ServerIdentity.MapVote.key(name)
	if key == "" or name == "MAP NAME" then return false end
	local changed = false
	if not state.maps[key] then
		vote.extra[key] = {n = name, i = icon}
		local map = {key = key, name = name, icon = icon}
		state.maps[key] = map
		table.insert(state.mapList, map)
		table.insert(vote.order, key)
		changed = true
	end
	if not icon or icon == "" or state.maps[key].icon or vote.icons[key] == icon then return changed end
	if ServerIdentity.MapVote.keyForIcon(state, icon, key) then return changed end
	local candidate = state.iconCandidates[key]
	if candidate and candidate.icon == icon and now - candidate.time >= 0.4 then
		vote.icons[key] = icon
		state.iconCandidates[key] = nil
		return true
	end
	if not candidate or candidate.icon ~= icon then state.iconCandidates[key] = {icon = icon, time = now} end
	return changed
end

function ServerIdentity.MapVote.sortFarm(state, farm)
	if not farm or not farm.hopOf then return end
	if farm.fix then pcall(farm.fix, function(key) return state.maps[key] ~= nil end) end
	local scores, measured, available, original = {}, {}, {}, {}
	for index, key in state.cfg.order do
		local score = farm.hopOf(key)
		if score then
			scores[key] = score
			table.insert(available, score)
		end
		measured[key] = farm.measured and farm.measured(key) or false
		original[key] = index
	end
	if #available == 0 and state.cfg.explore ~= true then return end
	table.sort(available)
	local median = available[math.ceil(math.max(#available, 1) / 2)] or 0
	local order = table.clone(state.cfg.order)
	table.sort(order, function(left, right)
		if (left == "barn") ~= (right == "barn") then return right == "barn" end
		if state.cfg.explore == true and measured[left] ~= measured[right] then return not measured[left] end
		local leftScore, rightScore = scores[left] or median, scores[right] or median
		if math.abs(leftScore - rightScore) > 0.01 then return leftScore < rightScore end
		return original[left] < original[right]
	end)
	state.cfg.order = order
end

function ServerIdentity.MapVote.record(state, message)
	if #state.log > 60 then table.remove(state.log, 1) end
	local now = state.context.environment.os.clock()
	table.insert(state.log, string.format("%.2f %s", now, message))
end

function ServerIdentity.MapVote.waitCharacter(state, previous, timeout)
	local context = state.context
	local started = context.environment.os.clock()
	while context.environment.os.clock() - started < timeout do
		if state.stop then return nil end
		local character = context.player.Character
		if character and character ~= previous then
			local humanoid = character:FindFirstChildOfClass("Humanoid")
			local root = character:FindFirstChild("HumanoidRootPart")
			if humanoid and root and humanoid.Health > 0 then return character, humanoid, root end
		end
		context.runService.Heartbeat:Wait()
	end
	return nil
end

function ServerIdentity.MapVote.hideFades(state)
	local gui = state.context.player:FindFirstChildOfClass("PlayerGui")
	local hidden = {}
	if not gui then return hidden end
	for _, name in {"SpawnFade", "CameraFade", "Fade"} do
		local fade = gui:FindFirstChild(name)
		if not fade or not fade:IsA("ScreenGui") or not fade.Enabled then continue end
		table.insert(hidden, fade)
		pcall(function() fade.Enabled = false end)
	end
	return hidden
end

function ServerIdentity.MapVote.restoreFades(state, hidden)
	if #hidden == 0 then return end
	local environment = state.context.environment
	environment.task.spawn(function()
		local started = environment.os.clock()
		while environment.os.clock() - started < 4 do
			local opaque = false
			for _, fade in hidden do
				for _, child in fade:GetChildren() do
					if child:IsA("Frame") and child.Visible and child.BackgroundTransparency < 0.98 then opaque = true end
				end
			end
			if not opaque then break end
			environment.task.wait(0.1)
		end
		for _, fade in hidden do
			pcall(function() if fade.Parent then fade.Enabled = true end end)
		end
	end)
end

function ServerIdentity.MapVote.protectGui(state)
	local playerGui = state.context.player:FindFirstChildOfClass("PlayerGui")
	local gui = playerGui and playerGui:FindFirstChild("MainGUI")
	if not gui or not gui:IsA("ScreenGui") or not gui.ResetOnSpawn then return nil end
	local ok = pcall(function() gui.ResetOnSpawn = false end)
	if not ok then return nil end
	return {gui = gui, resets = 0}
end

function ServerIdentity.MapVote.restoreGui(state, saved)
	if not saved or not saved.gui or not saved.gui.Parent then return end
	if saved.resets > 0 then
		state.context.environment.task.defer(function() pcall(saved.gui.Destroy, saved.gui) end)
		return
	end
	pcall(function() saved.gui.ResetOnSpawn = true end)
end

function ServerIdentity.MapVote.muteDeath(character)
	for _, object in character:GetDescendants() do
		if not object:IsA("Sound") or object.Name ~= "Died" and not object.Name:lower():find("death", 1, true) then continue end
		pcall(function()
			object.Volume = 0
			object:Stop()
		end)
	end
end

function ServerIdentity.MapVote.restoreInvisibility(state)
	local context, environment = state.context, state.context.environment
	environment.task.spawn(function()
		local started = environment.os.clock()
		while environment.os.clock() - started < 6 do
			local character = context.player.Character
			local humanoid = character and character:FindFirstChildOfClass("Humanoid")
			if humanoid and humanoid.Health > 0 and character:FindFirstChild("HumanoidRootPart") then break end
			environment.task.wait(0.1)
		end
		environment.task.wait(0.6)
		pcall(function()
			local globals = environment.getgenv()
			local getInvisible, setInvisible = globals.__skidafGetInvis, globals.__skidafSetInvis
			if setInvisible and (not getInvisible or not getInvisible()) then setInvisible(true) end
		end)
	end)
end

function ServerIdentity.MapVote.run(state, index, count)
	local vote = ServerIdentity.MapVote
	local context, environment = state.context, state.context.environment
	local settings = context.configuration
	state.busy, state.stop, state.idx, state.done, state.want, state.status = true, false, index, 0, count, "Voting"
	local fly = settings.fly and settings.fly.on
	if fly then settings.fly.on = false end
	local invisible = false
	pcall(function()
		local globals = environment.getgenv()
		if globals.__skidafGetInvis and globals.__skidafSetInvis and globals.__skidafGetInvis() then
			invisible = true
			globals.__skidafSetInvis(false)
		end
	end)
	local silent = state.cfg.silent ~= false
	local hidden = silent and vote.hideFades(state) or {}
	local gui = vote.protectGui(state)
	local ok, raised = pcall(function()
		local character, humanoid, root = vote.waitCharacter(state, nil, 15)
		local failures = 0
		while state.done < count do
			if state.stop then
				state.status = "Stopped"
				break
			end
			if not character then
				state.status = state.stop and "Stopped" or "No character"
				break
			end
			local pad = vote.readPad(state, index)
			if not pad or not pad.active then
				state.status = "Voting ended"
				break
			end
			state.status = "Voting"
			local before, started = pad.votes, environment.os.clock()
			local target = environment.CFrame.new(pad.detector.Position - environment.Vector3.new(0, 1.2, 0))
			vote.record(state, "tp " .. index .. " before=" .. before)
			local counted = false
			while environment.os.clock() - started < 1.2 and not state.stop do
				local current = vote.readPad(state, index)
				if not current or not current.active then break end
				if current.votes > before and environment.os.clock() - started >= 0.18 then
					counted = true
					break
				end
				if root.Parent then
					local delta = root.Position - current.detector.Position
					if environment.Vector3.new(delta.X, 0, delta.Z).Magnitude > 1.5 or math.abs(delta.Y) > 3.5 then
						root.CFrame = target * (root.CFrame - root.CFrame.Position)
						root.AssemblyLinearVelocity = environment.Vector3.zero
					end
				end
				context.runService.Heartbeat:Wait()
			end
			vote.record(state, "vote " .. tostring(counted) .. " dt=" .. string.format("%.2f", environment.os.clock() - started))
			if counted then
				state.done += 1
				failures = 0
			end
			if not counted then
				failures += 1
				if failures >= 2 then
					state.status = "Vote not counted"
					break
				end
			end
			if state.done >= count or state.stop then break end
			state.status = "Respawning"
			if silent then pcall(vote.muteDeath, character) end
			if gui then gui.resets += 1 end
			pcall(function() humanoid.Health = 0 end)
			started = environment.os.clock()
			character, humanoid, root = vote.waitCharacter(state, character, 15)
			vote.record(state, "respawned dt=" .. string.format("%.2f", environment.os.clock() - started))
			pad = vote.readPad(state, index)
			if not pad or not pad.active then
				state.status = "Voting ended"
				break
			end
		end
		if state.done >= count then state.status = "Done" end
	end)
	if not ok then
		state.status = "Error"
		vote.record(state, "err " .. tostring(raised))
	end
	vote.restoreGui(state, gui)
	vote.restoreFades(state, hidden)
	if fly then settings.fly.on = true end
	if invisible then vote.restoreInvisibility(state) end
	state.busy = false
end

function ServerIdentity.MapVote.start(state, index)
	if state.busy then return end
	local pad = ServerIdentity.MapVote.readPad(state, index)
	if not pad or not pad.active then
		state.status = "Waiting for vote"
		return
	end
	state.sel = index
	local count = math.clamp(math.floor(tonumber(state.cfg.count) or 10), 1, 100)
	state.context.environment.task.spawn(ServerIdentity.MapVote.run, state, index, count)
end

function ServerIdentity.MapVote.snapshot(state)
	local vote = ServerIdentity.MapVote
	local pads, active = {}, false
	for index = 1, 3 do
		pads[index] = vote.readPad(state, index)
		if pads[index] and pads[index].active then active = true end
	end
	if active then
		local previous, complete = {}, true
		for index = 1, 3 do
			local pad = pads[index]
			previous[index] = {n = pad and pad.name or "", i = pad and pad.icon or ""}
			if previous[index].n == "" then complete = false end
		end
		if complete then state.cfg.last = previous end
		return pads, true
	end
	if type(state.cfg.last) ~= "table" then return pads, false end
	for index = 1, 3 do
		local previous = state.cfg.last[index]
		if type(previous) ~= "table" or type(previous.n) ~= "string" or previous.n == "" then continue end
		pads[index] = {active = true, idle = true, name = previous.n,
			icon = vote.icon(state, vote.key(previous.n)) or previous.i, mode = "", votes = 0}
	end
	return pads, false
end

function ServerIdentity.MapVote.status(state, active)
	local translate = state.context.translation.tr
	local remaining = state.startT and math.max(0, math.ceil(15 - (state.context.environment.os.clock() - state.startT)))
	local suffix = active and remaining and "  ·  " .. remaining .. "s" or ""
	if state.busy then return translate(state.status ~= "" and state.status or "Voting") .. "  " .. state.done .. "/" .. state.want .. suffix end
	if state.status ~= "" and state.idx and state.done > 0 then return translate(state.status) .. "  +" .. state.done .. suffix end
	if state.status ~= "" and state.idx and state.status ~= "Voting" then return translate(state.status) .. suffix end
	return active and translate("Voting") .. suffix or translate("Waiting for vote")
end

function ServerIdentity.MapVote.autoStart(state)
	if state.closed or state.autoRan or state.busy or state.cfg.auto ~= true then return end
	local vote, context = ServerIdentity.MapVote, state.context
	local clock = context.environment.os.clock
	local started, changedAt, previous = clock(), clock(), nil
	while clock() - started < 1.2 do
		local signature, identified = "", 0
		for index = 1, 3 do
			local pad = vote.readPad(state, index)
			if not pad or not pad.active then continue end
			signature ..= "|" .. pad.icon
			if vote.keyForIcon(state, pad.icon) or pad.name ~= "" and pad.name ~= "MAP NAME" then identified += 1 end
		end
		if signature ~= previous then previous, changedAt = signature, clock() end
		if identified >= 3 and clock() - changedAt >= 0.12 then break end
		context.runService.Heartbeat:Wait()
	end
	if state.closed or state.autoRan or state.busy or state.cfg.auto ~= true then return end
	local pads, active = vote.snapshot(state)
	if not active then return end
	state.autoRan = true
	if state.cfg.farmSort == true then pcall(vote.sortFarm, state, sharedMapFarm) end
	for index = 1, 3 do
		local pad = pads[index]
		if pad and pad.active and not vote.keyForIcon(state, pad.icon) then vote.discover(state, pad.name, nil, clock()) end
	end
	local selected = vote.choose(state, pads)
	local descriptions = {}
	for index = 1, 3 do
		local pad = pads[index]
		descriptions[index] = pad and (vote.keyForIcon(state, pad.icon) or "?") .. "/" .. vote.key(pad.name) or "-"
	end
	vote.record(state, "auto pick " .. tostring(selected) .. " pads " .. table.concat(descriptions, " "))
	if selected then state.sel = selected; vote.start(state, selected) end
end

function ServerIdentity.MapVote.observe(state)
	local vote = ServerIdentity.MapVote
	local now = state.context.environment.os.clock()
	local pads, active = vote.snapshot(state)
	if active then
		local leadingVotes, leadingKey
		for index = 1, 3 do
			local pad = pads[index]
			if not pad or not pad.active then continue end
			if pad.name ~= "" then vote.discover(state, pad.name, pad.icon, now) end
			if leadingVotes == nil or pad.votes > leadingVotes then
				leadingVotes, leadingKey = pad.votes, vote.keyForIcon(state, pad.icon) or vote.key(pad.name)
			end
		end
		if leadingKey and leadingKey ~= "" then state.lead = leadingKey end
		if not state.wasActive then
			state.startT = now
			if not state.busy then state.idx, state.done, state.status = nil, 0, "" end
		end
		if state.cfg.auto == true and not state.autoRan and not state.busy and not state.autoPending then
			state.autoPending = true
			state.context.environment.task.spawn(function()
				pcall(vote.autoStart, state)
				state.autoPending = false
			end)
		end
	end
	if not active and state.wasActive then
		if state.lead then
			state.lastWin = {k = state.lead, t = now}
			vote.record(state, "win " .. state.lead)
		end
		state.lead, state.startT, state.autoRan = nil, nil, false
	end
	state.wasActive = active
	return pads, active
end

function ServerIdentity.MapVote.row(state, parent, index, compact)
	local context, environment = state.context, state.context.environment
	local create, enum = context.create, environment.Enum
	local frame = create("TextButton", {Name = "VoteRow" .. index, Text = "", AutoButtonColor = false, BorderSizePixel = 0,
		BackgroundColor3 = environment.Color3.fromRGB(27, 30, 37), Size = compact and environment.UDim2.new(1 / 3, -4, 1, 0)
			or environment.UDim2.new(1, 0, 0, 40), LayoutOrder = index, ZIndex = 8}, parent)
	context.corner(frame, compact and 8 or 10)
	local image = create("ImageLabel", {Name = "Map", BackgroundTransparency = 1, Image = "", ScaleType = enum.ScaleType.Crop,
		Position = compact and environment.UDim2.fromOffset(4, 4) or environment.UDim2.fromOffset(6, 5),
		Size = compact and environment.UDim2.new(1, -8, 0, 42) or environment.UDim2.fromOffset(52, 30), ZIndex = 9}, frame)
	context.corner(image, 7)
	local title = create("TextLabel", {Name = "MapName", BackgroundTransparency = 1, Text = "", TextSize = compact and 12 or 13,
		Font = voteFont("SemiBold"), TextColor3 = environment.Color3.new(1, 1, 1), TextTruncate = enum.TextTruncate.AtEnd,
		TextXAlignment = enum.TextXAlignment.Left, Position = compact and environment.UDim2.fromOffset(4, 48) or environment.UDim2.fromOffset(66, 5),
		Size = compact and environment.UDim2.new(1, -8, 0, 15) or environment.UDim2.new(1, -124, 0, 16), ZIndex = 9}, frame)
	local details = create("TextLabel", {Name = "Mode", BackgroundTransparency = 1, Text = "", TextSize = 11,
		Font = voteFont("Regular"), TextColor3 = environment.Color3.fromRGB(138, 143, 158), TextTruncate = enum.TextTruncate.AtEnd,
		TextXAlignment = enum.TextXAlignment.Left, Position = compact and environment.UDim2.fromOffset(4, 65) or environment.UDim2.fromOffset(66, 21),
		Size = compact and environment.UDim2.new(1, -8, 0, 14) or environment.UDim2.new(1, -124, 0, 12), ZIndex = 9}, frame)
	local votes = create("TextLabel", {Name = "Votes", BackgroundTransparency = 1, Text = "", TextSize = 11,
		Font = voteFont("Bold"), TextColor3 = environment.Color3.new(1, 1, 1),
		AnchorPoint = environment.Vector2.new(1, 0), Position = environment.UDim2.new(1, -6, 0, 5),
		Size = environment.UDim2.fromOffset(40, 14), ZIndex = 10}, frame)
	context.connect(frame.MouseButton1Click, function()
		state.sel = index
		ServerIdentity.MapVote.start(state, index)
	end)
	return {frame = frame, image = image, title = title, details = details, votes = votes}
end

function ServerIdentity.MapVote.rows(state, parent, compact)
	if not parent then return {} end
	local context, environment = state.context, state.context.environment
	local frame = context.create("Frame", {Name = "VoteList", BackgroundTransparency = 1,
		Size = compact and environment.UDim2.new(1, -20, 0, 84) or environment.UDim2.new(1, 0, 0, 128)}, parent)
	local layout = context.create("UIListLayout", {SortOrder = environment.Enum.SortOrder.LayoutOrder,
		FillDirection = compact and environment.Enum.FillDirection.Horizontal or environment.Enum.FillDirection.Vertical,
		Padding = environment.UDim.new(0, compact and 6 or 4)}, frame)
	local rows = {}
	for index = 1, 3 do rows[index] = ServerIdentity.MapVote.row(state, frame, index, compact) end
	return rows, frame, layout
end

function ServerIdentity.MapVote.renderRows(state, rows, pads)
	local environment = state.context.environment
	local signature = tostring(state.sel)
	for index = 1, 3 do
		local pad = pads[index]
		signature ..= "|" .. (pad and (pad.name .. pad.icon .. pad.mode .. tostring(pad.votes)) or "")
	end
	local signatures = state.rowsSignatures
	if not signatures then signatures = {}; state.rowsSignatures = signatures end
	if signatures[rows] == signature then return end
	signatures[rows] = signature
	for index, row in rows do
		local pad = pads[index]
		local visible = pad and pad.active
		row.title.Text = visible and pad.name ~= "" and pad.name or state.context.translation.tr("Waiting for vote")
		row.image.Image = visible and pad.icon or ""
		row.details.Text = visible and (pad.idle and "" or pad.mode) or ""
		row.votes.Text = visible and not pad.idle and tostring(pad.votes) or ""
		row.frame.BackgroundColor3 = voteThemeColor(index == state.sel and "ElementHover" or "Element")
	end
end

function ServerIdentity.MapVote.priorityRow(state, parent, map)
	local context, environment = state.context, state.context.environment
	local create, enum = context.create, environment.Enum
	local row = create("Frame", {Name = "Map_" .. map.key, Size = environment.UDim2.new(1, 0, 0, 32),
		BackgroundColor3 = environment.Color3.fromRGB(34, 37, 45), BorderSizePixel = 0, ZIndex = 3}, parent)
	context.corner(row, 8)
	local rank = create("TextLabel", {BackgroundTransparency = 1, Position = environment.UDim2.fromOffset(4, 0),
		Size = environment.UDim2.fromOffset(20, 32), Text = "", Font = voteFont("Bold"), TextSize = 12,
		TextColor3 = environment.Color3.fromRGB(214, 68, 88), ZIndex = 4}, row)
	local image = create("ImageLabel", {BackgroundTransparency = 1, Position = environment.UDim2.fromOffset(28, 4),
		Size = environment.UDim2.fromOffset(44, 24), Image = "", ScaleType = enum.ScaleType.Crop, ZIndex = 4}, row)
	context.corner(image, 6)
	local label = create("TextLabel", {BackgroundTransparency = 1, Position = environment.UDim2.fromOffset(80, 0),
		Size = environment.UDim2.new(1, -168, 1, 0), Text = map.name, Font = voteFont("SemiBold"), TextSize = 12,
		TextXAlignment = enum.TextXAlignment.Left, TextTruncate = enum.TextTruncate.AtEnd,
		TextColor3 = environment.Color3.new(1, 1, 1), ZIndex = 4}, row)
	local function button(text, offset, callback)
		local object = create("TextButton", {AnchorPoint = environment.Vector2.new(1, 0.5),
			Position = environment.UDim2.new(1, offset, 0.5, 0), Size = environment.UDim2.fromOffset(20, 24),
			Text = text, Font = voteFont("Bold"), TextSize = 14, BackgroundTransparency = 1,
			TextColor3 = environment.Color3.fromRGB(170, 175, 188), ZIndex = 5}, row)
		context.connect(object.MouseButton1Click, callback)
		return object
	end
	local function move(delta)
		local order = state.cfg.order
		local index = table.find(order, map.key)
		local target = index and index + delta
		if not target or target < 1 or target > #order then return end
		order[index], order[target] = order[target], order[index]
		ServerIdentity.MapVote.renderPriority(state)
	end
	local up = button("↑", -64, function() move(-1) end)
	local down = button("↓", -42, function() move(1) end)
	local toggle = button("", -8, function()
		state.cfg.off[map.key] = state.cfg.off[map.key] ~= true and true or nil
		ServerIdentity.MapVote.renderPriority(state)
	end)
	return {frame = row, rank = rank, image = image, label = label, up = up, down = down, toggle = toggle}
end

function ServerIdentity.MapVote.renderPriority(state)
	if not state.priorityList then return end
	local vote = ServerIdentity.MapVote
	local signature = {}
	for _, key in state.cfg.order do
		table.insert(signature, key .. ":" .. tostring(state.cfg.off[key] == true) .. ":" .. tostring(vote.icon(state, key)))
	end
	signature = table.concat(signature, "|")
	if signature == state.prioritySignature then return end
	state.prioritySignature = signature
	state.priorityRows = state.priorityRows or {}
	local rank = 0
	for index, key in state.cfg.order do
		local map = state.maps[key]
		if not map then continue end
		local row = state.priorityRows[key]
		if not row then
			row = vote.priorityRow(state, state.priorityList, map)
			state.priorityRows[key] = row
		end
		local off = state.cfg.off[key] == true
		if not off then rank += 1 end
		row.frame.LayoutOrder = index
		row.rank.Text = off and "·" or tostring(rank)
		row.image.Image = vote.icon(state, key) or ""
		row.image.ImageTransparency = off and 0.6 or 0
		row.label.TextTransparency = off and 0.5 or 0
		row.up.TextTransparency = index == 1 and 0.7 or 0
		row.down.TextTransparency = index == #state.cfg.order and 0.7 or 0
		row.toggle.Text = off and "○" or "●"
	end
end

function ServerIdentity.MapVote.resetPriority(state)
	local order = {}
	for _, map in state.mapList do table.insert(order, map.key) end
	state.cfg.order, state.cfg.off = order, {}
	ServerIdentity.MapVote.renderPriority(state)
end

function ServerIdentity.MapVote.panel(state)
	local context, environment = state.context, state.context.environment
	local window = context.window
	if not window or not window.Gui then return end
	local create, vector, dimension = context.create, environment.Vector2, environment.UDim2
	local viewport = context.workspace.CurrentCamera.ViewportSize
	local position = state.cfg.pos
	local x, y = math.floor(viewport.X / 2 - 336 * (window.OverlayScale or 1) / 2), 96
	if type(position) == "table" and tonumber(position.x) and tonumber(position.y) and position.x >= 0 and position.y >= 0
		and position.x < viewport.X - 40 and position.y < viewport.Y - 40 then x, y = position.x, position.y end
	local panel = create("Frame", {Name = "skidafVotePanel", Position = dimension.fromOffset(x, y), Size = dimension.fromOffset(336, 134),
		BackgroundTransparency = 1, BorderSizePixel = 0, Visible = false, ZIndex = 6}, window.Gui)
	local body = create("CanvasGroup", {Name = "Body", Size = dimension.fromScale(1, 1), BackgroundTransparency = UbunLuaU.Transparent and math.clamp((UbunLuaU.Transparency or 0) * 0.6, 0, 0.95) or 0,
		BackgroundColor3 = environment.Color3.fromRGB(27, 30, 37), GroupTransparency = 1, BorderSizePixel = 0, ZIndex = 6}, panel)
	context.corner(body, 12)
	local scale = create("UIScale", {Scale = window.OverlayScale or 1}, panel)
	local function clampPosition()
		if not panel.Parent or panel.AbsoluteSize.X <= 0 or panel.AbsoluteSize.Y <= 0 then return end
		local size, current = context.workspace.CurrentCamera.ViewportSize, panel.Position
		local px = math.clamp(current.X.Offset, 4, math.max(4, size.X - panel.AbsoluteSize.X - 4))
		local py = math.clamp(current.Y.Offset, 4, math.max(4, size.Y - panel.AbsoluteSize.Y - 4))
		if px ~= current.X.Offset or py ~= current.Y.Offset then panel.Position = dimension.fromOffset(px, py) end
	end
	pcall(function()
		window:OnScreenScale(function(value)
			if not panel.Parent then return false end
			scale.Scale = value
			environment.task.defer(clampPosition)
		end)
	end)
	context.connect(panel:GetPropertyChangedSignal("Visible"), function()
		if panel.Visible then environment.task.defer(clampPosition) end
	end)
	local header = create("Frame", {Name = "Head", BackgroundTransparency = 1, Size = dimension.new(1, 0, 0, 36),
		ZIndex = 7, Active = true}, body)
	create("TextLabel", {Text = context.translation.tr("Map Vote"), BackgroundTransparency = 1,
		Size = dimension.new(1, -175, 0, 15), Position = dimension.fromOffset(10, 4), TextSize = 14,
		Font = voteFont("Bold"), TextColor3 = environment.Color3.new(1, 1, 1),
		TextXAlignment = environment.Enum.TextXAlignment.Left, ZIndex = 8}, header)
	local status = create("TextLabel", {Name = "Status", Text = "", BackgroundTransparency = 1,
		Size = dimension.new(1, -175, 0, 12), Position = dimension.fromOffset(10, 19), TextSize = 11,
		Font = voteFont("Regular"), TextColor3 = environment.Color3.fromRGB(138, 143, 158),
		TextXAlignment = environment.Enum.TextXAlignment.Left, ZIndex = 8}, header)
	local function button(text, xOffset, width, callback)
		local object = create("TextButton", {Text = text, AnchorPoint = vector.new(1, 0), Position = dimension.new(1, xOffset, 0, 7),
			Size = dimension.fromOffset(width, 22), Font = voteFont("Bold"), TextSize = 11,
			BackgroundColor3 = environment.Color3.fromRGB(34, 37, 45), TextColor3 = environment.Color3.new(1, 1, 1),
			BorderSizePixel = 0, ZIndex = 9}, body)
		context.corner(object, 8)
		context.connect(object.MouseButton1Click, callback)
		return object
	end
	local stop = button(context.translation.tr("Stop"), -88, 46, function() state.stop = true end)
	button("−", -60, 20, function() ServerIdentity.MapVote.changeCount(state, -1) end)
	button("+", -10, 20, function() ServerIdentity.MapVote.changeCount(state, 1) end)
	local count = create("TextLabel", {BackgroundTransparency = 1, AnchorPoint = vector.new(1, 0), Position = dimension.new(1, -30, 0, 7),
		Size = dimension.fromOffset(30, 22), Text = tostring(state.cfg.count), Font = voteFont("Bold"), TextSize = 11,
		TextColor3 = environment.Color3.new(1, 1, 1), ZIndex = 9}, body)
	local rows, rowFrame = ServerIdentity.MapVote.rows(state, body, true)
	rowFrame.Position = dimension.fromOffset(10, 40)
	state.panel, state.panelBody, state.panelRows, state.panelStatus, state.panelStop, state.panelCount = panel, body, rows, status, stop, count
	state.panelShowing = false
	local drag
	context.connect(header.InputBegan, function(input)
		local kind = input.UserInputType
		if kind ~= environment.Enum.UserInputType.MouseButton1 and kind ~= environment.Enum.UserInputType.Touch then return end
		drag = {input = input, origin = input.Position, position = panel.Position}
		local connection
		connection = input.Changed:Connect(function()
			if input.UserInputState ~= environment.Enum.UserInputState.End then return end
			drag = nil
			connection:Disconnect()
			state.cfg.pos = {x = panel.Position.X.Offset, y = panel.Position.Y.Offset}
		end)
	end)
	context.connect(context.inputService.InputChanged, function(input)
		if not drag then return end
		if input.UserInputType ~= environment.Enum.UserInputType.MouseMovement and input ~= drag.input then return end
		local delta = input.Position - drag.origin
		local size = context.workspace.CurrentCamera.ViewportSize
		local px = math.clamp(drag.position.X.Offset + delta.X, 4, math.max(4, size.X - panel.AbsoluteSize.X - 4))
		local py = math.clamp(drag.position.Y.Offset + delta.Y, 4, math.max(4, size.Y - panel.AbsoluteSize.Y - 4))
		panel.Position = dimension.fromOffset(px, py)
	end)
	if context.applyHooks then table.insert(context.applyHooks, function()
		local saved = state.cfg.pos
		if type(saved) ~= "table" or not tonumber(saved.x) or not tonumber(saved.y) then return end
		local size = context.workspace.CurrentCamera.ViewportSize
		panel.Position = dimension.fromOffset(math.clamp(tonumber(saved.x), 0, math.max(0, size.X - 40)),
			math.clamp(tonumber(saved.y), 0, math.max(0, size.Y - 40)))
	end) end
end

function ServerIdentity.MapVote.panelVisibility(state, visible)
	if not state.panel or state.panelShowing == visible then return end
	state.panelShowing = visible
	local context, environment = state.context, state.context.environment
	if visible then state.panel.Visible = true end
	local duration = visible and 0.28 or 0.22
	pcall(function()
		context.tweenService:Create(state.panelBody, environment.TweenInfo.new(duration), {GroupTransparency = visible and 0 or 1}):Play()
	end)
	if visible then return end
	environment.task.delay(0.24, function()
		if not state.panelShowing then pcall(function() state.panel.Visible = false end) end
	end)
end

function ServerIdentity.MapVote.changeCount(state, direction)
	local count = math.floor(tonumber(state.cfg.count) or 10)
	local step = (count > 10 or count == 10 and direction > 0) and 5 or 1
	state.cfg.count = math.clamp(count + direction * step, 1, 100)
	if state.countSlider then state.countSlider.Set(state.cfg.count) end
end

function ServerIdentity.MapVote.controls(state)
	local context, vote = state.context, ServerIdentity.MapVote
	local section = context.section
	section:Group({Title = I18N.tr("Map Vote"), Side = "Left"})
	state.rows = vote.rows(state, section:Container(), false)
	state.countSlider = section:Slider({Text = I18N.tr("Votes to add"), Min = 1, Max = 100, Default = state.cfg.count, Decimals = 0,
		Callback = function(value) state.cfg.count = math.clamp(math.floor(tonumber(value) or 10), 1, 100) end})
	section:Button({Text = I18N.tr("Dupe Votes"), Callback = function() vote.start(state, state.sel or 1) end})
	section:Button({Text = I18N.tr("Stop"), Callback = function() state.stop = true end})
	state.statusLabel = section:Note({Text = I18N.tr("Waiting for vote")})
	section:Toggle({Text = I18N.tr("Vote Panel"), Default = state.cfg.panel ~= false, Callback = function(value) state.cfg.panel = not not value end})
	section:Toggle({Text = I18N.tr("Silent Respawn"), Default = state.cfg.silent ~= false, Callback = function(value) state.cfg.silent = not not value end})
	section:Group({Title = I18N.tr("Auto Dupe"), Side = "Right"})
	section:Toggle({Text = I18N.tr("Auto Dupe"), Default = state.cfg.auto == true, Callback = function(value)
		state.cfg.auto = not not value
		if value then context.environment.task.defer(vote.autoStart, state) end
	end})
	section:Toggle({Text = I18N.tr("Farm Priority"), Default = state.cfg.farmSort == true, Callback = function(value)
		state.cfg.farmSort = not not value
		if value then pcall(vote.sortFarm, state, sharedMapFarm) end
		vote.renderPriority(state)
	end})
	section:Toggle({Text = I18N.tr("Explore Maps"), Default = state.cfg.explore == true, Callback = function(value)
		state.cfg.explore = not not value
		if state.cfg.farmSort then pcall(vote.sortFarm, state, sharedMapFarm) end
		vote.renderPriority(state)
	end})
	section:Dropdown({Text = I18N.tr("Other maps"), Default = state.cfg.fallback, Options = {
		{code = "skip", label = I18N.tr("Don't dupe")}, {code = "leading", label = I18N.tr("Dupe most voted")}, {code = "first", label = I18N.tr("Dupe first map")}},
		Callback = function(value) state.cfg.fallback = value end})
	section:Header("Map Priority", "Right")
	local container = section:Container()
	if container then
		local environment = context.environment
		state.priorityList = context.create("Frame", {Name = "PrioList", BackgroundTransparency = 1,
			Size = environment.UDim2.new(1, 0, 0, 0), AutomaticSize = environment.Enum.AutomaticSize.Y}, container)
		context.create("UIListLayout", {Padding = environment.UDim.new(0, 3), SortOrder = environment.Enum.SortOrder.LayoutOrder}, state.priorityList)
		vote.renderPriority(state)
	end
	section:Button({Text = I18N.tr("Reset Priority"), Callback = function() vote.resetPriority(state) end})
end

function ServerIdentity.MapVote.install(context)
	local vote = ServerIdentity.MapVote
	local state = vote.create(context)
	state.iconFor = function(name) return vote.icon(state, vote.key(name)) end
	state.isKey = function(key) return state.maps[key] ~= nil end
	state.sortFarm = function()
		vote.sortFarm(state, sharedMapFarm)
		vote.renderPriority(state)
	end
	sharedVoteDbg = state
	pcall(vote.panel, state)
	context.environment.task.spawn(function()
		local lastObservation = -math.huge
		local pads, active = {}, false
		while not state.closed and context.isAlive() do
			pcall(function()
				local now = context.environment.os.clock()
				if now - lastObservation >= 0.25 then
					pads, active = vote.observe(state)
					vote.renderPriority(state)
					lastObservation = now
				end
				vote.renderRows(state, state.rows, pads)
				local status = vote.status(state, active)
				if state.statusLabel then state.statusLabel.Text = status end
				if state.panel then
					vote.panelVisibility(state, state.cfg.panel ~= false and (active or state.busy))
					if state._panelStatus ~= status or state._panelCount ~= tostring(state.cfg.count) or state._panelBusy ~= state.busy then
						state._panelStatus, state._panelCount, state._panelBusy = status, tostring(state.cfg.count), state.busy
						state.panelStatus.Text, state.panelCount.Text = status, tostring(state.cfg.count)
						state.panelStop.Visible = state.busy
					end
					vote.renderRows(state, state.panelRows, pads)
				end
			end)
			context.environment.task.wait(0.1)
		end
	end)
	return state, function()
		state.closed, state.stop = true, true
		if state.panel then state.panel:Destroy() end
	end
end

local function MapVoteControls(context, state)
	local vote = ServerIdentity.MapVote
	state.rows = {}
	local rows = stats(voteTab, "Live", {"Status", "Choice 1", "Choice 2", "Choice 3"})
	local owner = section(voteTab, "Map Vote")
	slider(owner, "VoteCount", "Votes to add", 1, 100, state.cfg.count, 0, "", function(value)
		state.cfg.count = clamp(floor(tonumberFn(value) or 10), 1, 100)
	end)
	button(owner, "Dupe Votes", nil, function() vote.start(state, state.sel or 1) end)
	button(owner, "Stop", nil, function() state.stop = true end)
	toggle(owner, "VotePanel", "Vote Panel", nil, state.cfg.panel ~= false, function(value) state.cfg.panel = not not value end)
	toggle(owner, "VoteSilent", "Silent Respawn", nil, state.cfg.silent ~= false, function(value) state.cfg.silent = not not value end)
	local auto = section(voteTab, "Auto Dupe")
	toggle(auto, "VoteAuto", "Auto Dupe", nil, state.cfg.auto == true, function(value)
		state.cfg.auto = not not value
		if value then taskDefer(vote.autoStart, state) end
	end)
	toggle(auto, "FarmPriority", "Farm Priority", nil, state.cfg.farmSort == true, function(value)
		state.cfg.farmSort = not not value
		if value then pcallFn(vote.sortFarm, state, sharedMapFarm) end
	end)
	toggle(auto, "ExploreMaps", "Explore Maps", nil, state.cfg.explore == true, function(value)
		state.cfg.explore = not not value
		if state.cfg.farmSort then pcallFn(vote.sortFarm, state, sharedMapFarm) end
	end)
	dropdown(auto, "OtherMaps", "Other maps", {
		{code = "skip", label = "Don't dupe"},
		{code = "leading", label = "Dupe most voted"},
		{code = "first", label = "Dupe first map"},
	}, state.cfg.fallback, function(value) state.cfg.fallback = value end)
	local prio = section(voteTab, "Map Priority")
	local prioRows = {}
	local savedVote, saveTick = "", 0
	local function ensurePrio(key)
		local existing = prioRows[key]
		if existing then return existing end
		local map = state.maps[key]
		if not map then return nil end
		local entry = {}
		entry.label = prio:AddLabel(map.name)
		local group = prio:AddButtonGroup({Buttons = {
			{Title = "↑", Callback = function()
				local order = state.cfg.order
				local index = table.find(order, key)
				local target = index and index - 1
				if not target or target < 1 then return end
				order[index], order[target] = order[target], order[index]
			end},
			{Title = "↓", Callback = function()
				local order = state.cfg.order
				local index = table.find(order, key)
				local target = index and index + 1
				if not target or target > #order then return end
				order[index], order[target] = order[target], order[index]
			end},
			{Title = I18N.tr(state.cfg.off[key] == true and "Enable" or "Disable"), Callback = function()
				state.cfg.off[key] = state.cfg.off[key] ~= true and true or nil
			end},
		}})
		entry.toggleButton = group.Buttons and group.Buttons[3] or nil
		prioRows[key] = entry
		return entry
	end
	local function refreshPrio()
		local rank = 0
		for index, key in ipairs(state.cfg.order) do
			local map = state.maps[key]
			if map then
				local entry = ensurePrio(key)
				local off = state.cfg.off[key] == true
				if not off then rank += 1 end
				if entry then
					entry.label:SetText((off and "· " or tostringFn(rank) .. ". ") .. map.name .. (off and I18N.tr(" (off)") or ""))
					if entry.toggleButton and entry.toggleButton.SetTitle then
						pcallFn(function() entry.toggleButton:SetTitle(I18N.tr(off and "Enable" or "Disable")) end)
					end
				end
			end
		end
	end
	button(prio, "Reset Priority", nil, function() vote.resetPriority(state) end)
	task.spawn(function()
		while context.isAlive() do
			task.wait(0.4)
			pcallFn(function()
				local pads, active = vote.snapshot(state)
				setRow(rows.Status, vote.status(state, active))
				for index = 1, 3 do
					local pad = pads[index]
					local choice = pad and pad.active and ((pad.name ~= "" and pad.name or "Waiting for vote")
						.. (pad.mode ~= "" and " · " .. pad.mode or "") .. " · " .. tostringFn(pad.votes) .. " votes"
						.. (state.sel == index and " ●" or "")) or "-"
					setRow(rows["Choice " .. index], choice)
				end
				refreshPrio()
				saveTick += 1
				if saveTick >= 8 then
					saveTick = 0
					local encoded = http:JSONEncode(state.cfg)
				if encoded ~= savedVote then savedVote = encoded; saveSettings() end
				end
			end)
		end
	end)
	refreshPrio()
end

local CoinAura = {}

function CoinAura.install(context, farmState)
	local environment = context.environment
	local touchFn = type(environment.firetouchinterest) == "function" and environment.firetouchinterest or nil
	local state = {on = context.configuration.farm.coinAura == true,
		radius = tonumberFn(context.configuration.farm.coinAuraRadius) or 5}
	taskSpawn(function()
		while context.isAlive() do
			taskWait(0.1)
			if not state.on then continue end
			pcallFn(function()
				local character = context.player.Character
				local humanoid = character and character:FindFirstChildOfClass("Humanoid")
				local root = character and character:FindFirstChild("HumanoidRootPart")
				if not root or not humanoid or humanoid.Health <= 0 then return end
				local radiusSq = state.radius * state.radius
				local origin = root.Position
				for _, container in FarmState.containers(context, farmState, clock()) do
					if not container.Parent then continue end
					for _, coin in container:GetChildren() do
						if not coin:IsA("BasePart") then continue end
						local dx = coin.Position.X - origin.X
						local dy = coin.Position.Y - origin.Y
						local dz = coin.Position.Z - origin.Z
						if dx * dx + dy * dy + dz * dz > radiusSq then continue end
						if not FarmState.validCoin(context, farmState, coin) then continue end
						if touchFn then
							pcallFn(function() touchFn(root, coin, 0); touchFn(root, coin, 1) end)
						else
							FarmMotion.touch(context, character, coin)
						end
					end
				end
			end)
		end
	end)
	return state
end

function CoinAura.controls(context, state)
	local settings = context.configuration.farm
	local owner = section(coinTab, "Coin Aura")
	toggle(owner, "CoinAura", "Coin Aura", "Collects coins within radius around you.", state.on, function(value)
		state.on = not not value
		store(settings, "coinAura", state.on)
	end)
	slider(owner, "CoinAuraRadius", "Aura Radius", 5, 60, state.radius, 0, " studs", function(value)
		state.radius = value
		store(settings, "coinAuraRadius", value)
	end)
end

local function teleportToPlace(context, placeId)
	local environment = context.environment
	local queue = environment.syn and environment.syn.queue_on_teleport or environment.queue_on_teleport
		or environment.queueonteleport or environment.fluxus and environment.fluxus.queue_on_teleport
	if type(queue) ~= "function" then
		notify(string.format(I18N.tr("Failed TP! %s"), "queue_on_teleport unavailable"), "error")
		return
	end
	local key = rawgetFn(globals, "script_key")
	if type(key) ~= "string" or key == "" then key = rawgetFn(environment._G or {}, "script_key") end
	local prefix = type(key) == "string" and key ~= ""
		and string.format("script_key = %q\npcall(function() getgenv().script_key = %q end)\n", key, key) or ""
	local source = prefix .. 'if not game:IsLoaded() then game.Loaded:Wait() end\ntask.wait(1)\nif getgenv().__skidafAutoFarmStandalone then return end\nlocal claim = {queuedAt = os.clock()}\ngetgenv().__skidafAutoFarmStandalone = claim\nlocal ok = pcall(function() loadstring(game:HttpGet("https://filho.wtf/TESTFAA.lua"))() end)\nif not ok and getgenv().__skidafAutoFarmStandalone == claim then getgenv().__skidafAutoFarmStandalone = nil end'
	local queued, queueErr = pcallFn(queue, source)
	if not queued then
		notify(string.format(I18N.tr("Failed TP! %s"), tostringFn(queueErr)), "error")
		return
	end
	local ok, err = pcallFn(function() context.teleport:Teleport(placeId, context.player) end)
	if not ok then ok, err = pcallFn(function() context.teleport:TeleportToPlaceInstance(placeId, environment.game.JobId, context.player) end) end
	if not ok then
		local okPrompt, errPrompt = pcallFn(function() context.guiService:OpenGameInvitePrompt(context.player, placeId) end)
		if not okPrompt then
			local ok2, err2 = pcallFn(function() context.teleport:PromptGameInvite(context.player) end)
			ok, err = ok2, err2
		else
			ok, err = okPrompt, errPrompt
		end
	end
	if not ok then notify(string.format(I18N.tr("Failed TP! %s"), tostringFn(err)), "error") end
end

local AntiAFK = {}

function AntiAFK.install(context)
	local environment = context.environment
	local workspace = context.workspace
	local player = context.player
	local state = {on = context.configuration.farm.antiAfk == true}
	local virtualUser
	pcallFn(function()
		local service = game:GetService("VirtualUser")
		virtualUser = type(cloneref) == "function" and cloneref(service) or service
	end)
	local disabledConnections = {}
	local idleTracking
	local onIdled
	local function findIdleTracking()
		local scripts = player:FindFirstChild("PlayerScripts")
		local core = scripts and scripts:FindFirstChild("Scripts")
		core = core and core:FindFirstChild("Core")
		return core and core:FindFirstChild("Idle Tracking") or nil
	end
	local function disableIdleHandlers()
		local getConnections = type(getconnections) == "function" and getconnections or get_signal_cons
		if type(getConnections) == "function" then
			pcallFn(function()
				for _, connection in ipairs(getConnections(player.Idled)) do
					if connection.Function ~= onIdled and not disabledConnections[connection] then
						local okDisable = false
						if connection.Disable then
							okDisable = pcallFn(function() connection:Disable() end)
						elseif connection.Disconnect then
							okDisable = pcallFn(function() connection:Disconnect() end)
						end
						if okDisable then disabledConnections[connection] = true end
					end
				end
			end)
		end
		pcallFn(function()
			idleTracking = idleTracking or findIdleTracking()
			if idleTracking and idleTracking.Enabled then idleTracking.Enabled = false end
		end)
	end
	local function enableIdleHandlers()
		for connection in pairs(disabledConnections) do
			pcallFn(function() connection:Enable() end)
		end
		disabledConnections = {}
		pcallFn(function() if idleTracking then idleTracking.Enabled = true end end)
	end
	local function poke()
		if type(isrbxactive) == "function" then
			local okActive, active = pcallFn(isrbxactive)
			if okActive and active == false then return end
		end
		if type(mousemoverel) == "function" then
			pcallFn(function() mousemoverel(1, 0); mousemoverel(-1, 0) end)
		end
		if type(keyclick) == "function" then
			pcallFn(function() keyclick(161) end)
		elseif type(keypress) == "function" and type(keyrelease) == "function" then
			pcallFn(function() keypress(161); task.wait(0.05); keyrelease(161) end)
		end
		if virtualUser then
			pcallFn(function() virtualUser:CaptureController() end)
			local camera = workspace.CurrentCamera
			local sent = false
			if camera then
				sent = pcallFn(function()
					virtualUser:Button2Down(Vector2.new(), camera.CFrame)
					task.wait(0.1)
					virtualUser:Button2Up(Vector2.new(), camera.CFrame)
				end)
			end
			if not sent then pcallFn(function() virtualUser:ClickButton2(Vector2.new()) end) end
		end
	end
	state.setEnabled = function(value)
		state.on = not not value
		if state.on then disableIdleHandlers() else enableIdleHandlers() end
	end
	onIdled = function()
		if state.on then poke() end
	end
	local idleConnection = context.connect(player.Idled, onIdled)
	taskSpawn(function()
		while context.isAlive() do
			taskWait(55)
			if state.on then disableIdleHandlers(); poke() end
		end
	end)
	if state.on then disableIdleHandlers() end
	return state, function()
		enableIdleHandlers()
		pcallFn(function() idleConnection:Disconnect() end)
	end
end

function AntiAFK.controls(context, state)
	local settings = context.configuration.farm
	local owner = section(coinTab, "Anti AFK")
	toggle(owner, "AntiAFK", "Disable AFK Kick", "Prevents the 20 minute AFK kick.", state.on, function(value)
		state.setEnabled(value)
		store(settings, "antiAfk", state.on)
	end)
	button(owner, "Teleport to Sub-Place", nil, function() teleportToPlace(context, 80469437126309) end)
	button(owner, "TP To Normal MM2", nil, function() teleportToPlace(context, 142823291) end)
end

local UserCounter = {}

function UserCounter.install(label)
	if type(WebSocket) ~= "table" or type(WebSocket.connect) ~= "function" then return nil end
	local running = true
	local socket
	local shown = false
	local backoff = 2
	local function hide()
		if shown then shown = false; label:SetVisible(false) end
	end
	local function show(count)
		label:SetText(I18N.tr("Players Online") .. ": " .. tostring(math.floor(count)))
		if not shown then shown = true; label:SetVisible(true) end
	end
	local function showLoading()
		label:SetText(I18N.tr("Loading..."))
		if not shown then shown = true; label:SetVisible(true) end
	end
	local function showError(err)
		label:SetText(I18N.tr("Error") .. ": " .. tostring(err))
		if not shown then shown = true; label:SetVisible(true) end
	end
	local function handleMessage(text)
		if text == "pong" then return end
		local ok, data = pcallFn(function() return http:JSONDecode(text) end)
		if ok and type(data) == "table" and data.type == "user_count" and type(data.count) == "number" then
			show(data.count)
		end
	end
	local connect
	local function scheduleReconnect()
		if not running then return end
		taskDelay(backoff, connect)
		backoff = math.min(backoff * 2, 60)
	end
	connect = function()
		if not running then return end
		showLoading()
		local ok, result = pcallFn(WebSocket.connect, "ws://78.154.103.34:13710/server/connect")
		if not ok then showError(result); scheduleReconnect(); return end
		socket = result
		local thisSocket = socket
		socket.OnMessage:Connect(function(text)
			if socket ~= thisSocket then return end
			backoff = 2
			handleMessage(text)
		end)
		socket.OnClose:Connect(function()
			if socket ~= thisSocket then return end
			socket = nil
			hide()
			scheduleReconnect()
		end)
	end
	taskSpawn(function()
		while running do
			if socket then pcallFn(function() socket:Send("ping") end) end
			taskWait(15)
		end
	end)
	showLoading()
	taskSpawn(connect)
	return function()
		running = false
		hide()
		if socket then pcallFn(function() socket:Close() end) end
	end
end

local AltControl = {}

function AltControl.install(context, api)
	local environment = context.environment
	local state = {
		running = true,
		connected = false,
		authed = false,
		isLeader = false,
		token = nil,
		group = nil,
		username = nil,
		selected = nil,
		members = {},
		progress = {},
		webhookUrl = "",
		webhookOn = false,
		webhookEvery = 10,
		userIds = {},
		ui = {},
	}
	local socket
	local backoff = 2
	local function saveCredentials()
		if not environment.writefile then return end
		pcallFn(function()
			environment.writefile("skidaf_altcontrol.json", http:JSONEncode({
				token = state.token,
				group = state.group,
				username = state.username,
				webhookUrl = state.webhookUrl,
				webhookOn = state.webhookOn,
				webhookEvery = state.webhookEvery,
			}))
		end)
	end
	local function loadCredentials()
		if not environment.readfile then return end
		local ok, text = pcallFn(function() return environment.readfile("skidaf_altcontrol.json") end)
		if not ok or type(text) ~= "string" then return end
		local okDecode, data = pcallFn(function() return http:JSONDecode(text) end)
		if not okDecode or type(data) ~= "table" then return end
		state.token = type(data.token) == "string" and data.token or nil
		state.group = type(data.group) == "string" and data.group or nil
		state.username = type(data.username) == "string" and data.username or nil
		state.webhookUrl = type(data.webhookUrl) == "string" and data.webhookUrl or ""
		state.webhookOn = data.webhookOn == true
		state.webhookEvery = math.clamp(tonumber(data.webhookEvery) or 10, 1, 60)
	end
	loadCredentials()
	local function setStatus(text)
		local label = state.ui.controlStatus or state.ui.loginStatus
		if label then label:SetText(escape(text)) end
	end
	local function sendTable(tbl)
		if not socket then return false end
		return pcallFn(function() socket:Send(http:JSONEncode(tbl)) end)
	end
	local function confirmDialog(title, content, confirmTitle, onConfirm)
		pcallFn(function()
			Window:Dialog({Title = title, Content = content, Dismissible = true, Buttons = {
				{Title = I18N.tr("Cancel"), Style = "Default"},
				{Title = confirmTitle, Style = "Danger", Callback = function() onConfirm() end},
			}})
		end)
	end
	local function requestMembers()
		if state.authed then sendTable({type = "members"}) end
	end
	local function destroySection(sectionObj)
		if not sectionObj then return end
		local ok = pcallFn(function() sectionObj:Destroy() end)
		if not ok then pcallFn(function() sectionObj:SetVisible(false) end) end
	end
	local function ownProgress()
		local bagNow, bagMax = api.getBag()
		return {
			session = api.getSession(),
			total = api.getTotal(),
			rate = api.getRate(),
			bag = tostringFn(bagNow) .. "/" .. tostringFn(bagMax),
			status = api.getStatus(),
			method = context.configuration.farm.method,
			farming = api.getEnabled(),
		}
	end
	local function refreshProgress()
		local rows = state.ui.progressRows
		if not rows then return end
		local selected = state.selected
		local prog = selected == state.username and ownProgress() or state.progress[selected]
		setRow(rows.Selected, selected or "-")
		if not prog then
			setRow(rows.Status, "-")
			setRow(rows.Session, "-")
			setRow(rows.Total, "-")
			setRow(rows.Rate, "-")
			setRow(rows.Bag, "-")
			setRow(rows.Method, "-")
			return
		end
		local statusText = ({farming = "Farming", waiting = "Waiting", spectating = "Spectating", full = "Full bag"})[prog.status] or prog.status or "-"
		setRow(rows.Status, statusText)
		setRow(rows.Session, prog.session)
		setRow(rows.Total, prog.total)
		setRow(rows.Rate, prog.rate)
		setRow(rows.Bag, prog.bag ~= "" and prog.bag or "-")
		setRow(rows.Method, prog.method ~= "" and prog.method or "-")
	end
	local refreshMembers
	local function resolveUserIds()
		local missing = {}
		for _, member in ipairs(state.members) do
			if not state.userIds[member.username] then table.insert(missing, member.username) end
		end
		if #missing == 0 then return end
		taskSpawn(function()
			local request = environment.syn and environment.syn.request or environment.http_request or environment.request
				or environment.http and environment.http.request
			if type(request) ~= "function" then return end
			local ok, response = pcallFn(request, {Url = "https://users.roblox.com/v1/usernames/users", Method = "POST",
				Headers = {["Content-Type"] = "application/json"}, Body = http:JSONEncode({usernames = missing, excludeBannedUsers = false})})
			if not ok or type(response) ~= "table" then return end
			local body = response.Body or response.body
			if type(body) ~= "string" then return end
			local okDecode, data = pcallFn(function() return http:JSONDecode(body) end)
			if not okDecode or type(data) ~= "table" or type(data.data) ~= "table" then return end
			local changed = false
			for _, entry in ipairs(data.data) do
				if type(entry) == "table" and entry.name and entry.id then
					state.userIds[entry.name] = entry.id
					changed = true
				end
			end
			if changed then refreshMembers() end
		end)
	end
	refreshMembers = function()
		local dropdown = state.ui.dropdown
		if not dropdown then return end
		local labels, nameByLabel, counts = {}, {}, {}
		for _, member in ipairs(state.members) do counts[member.username] = (counts[member.username] or 0) + 1 end
		for _, member in ipairs(state.members) do
			local label = member.username
			if counts[member.username] > 1 then label = label .. " (#" .. string.sub(tostring(member.username), 1, 4) .. ")" end
			if member.role == "leader" then label = label .. " ★" end
			if not member.online then label = label .. " (offline)" end
			table.insert(labels, label)
			nameByLabel[label] = member.username
			if member.progress then state.progress[member.username] = member.progress end
		end
		state.ui.nameByLabel = nameByLabel
		if #labels == 0 then labels = {"-"} end
		pcallFn(function() dropdown:SetValues(labels) end)
		local chosen
		for _, label in ipairs(labels) do
			if nameByLabel[label] == state.selected then chosen = label; break end
		end
		if not chosen then
			for _, label in ipairs(labels) do
				if nameByLabel[label] == state.username then chosen = label; break end
			end
		end
		chosen = chosen or labels[1]
		state.selected = nameByLabel[chosen]
		pcallFn(function() dropdown:SetValue(chosen, true) end)
		resolveUserIds()
		refreshProgress()
	end
	local buildLogin
	local buildControl
	local function teardownToLogin(statusText)
		state.authed = false
		state.isLeader = false
		state.token = nil
		state.group = nil
		state.selected = nil
		state.members = {}
		state.progress = {}
		saveCredentials()
		destroySection(state.ui.controlSection)
		destroySection(state.ui.progressSection)
		destroySection(state.ui.actionsSection)
		destroySection(state.ui.webhookSection)
		state.ui.controlSection, state.ui.progressSection, state.ui.actionsSection, state.ui.webhookSection = nil, nil, nil, nil
		state.ui.dropdown, state.ui.controlStatus, state.ui.progressRows = nil, nil, nil
		buildLogin(statusText)
	end
	local function onAuthed(data)
		state.group = data.group or state.group
		state.username = data.username or state.username
		state.isLeader = data.role == "leader"
		if type(data.webhook) == "table" then
			if type(data.webhook.url) == "string" then state.webhookUrl = data.webhook.url end
			state.webhookOn = data.webhook.on == true
			state.webhookEvery = math.clamp(math.floor(tonumber(data.webhook.every) or 10), 1, 60)
		end
		if data.token then state.token = data.token end
		state.authed = true
		saveCredentials()
		destroySection(state.ui.loginSection)
		state.ui.loginSection, state.ui.loginStatus = nil, nil
		buildControl()
		requestMembers()
	end
	local function syncFarmToggle()
		pcallFn(function()
			local opt = UbunLuaU.Options["AF_Enabled"]
			if opt and opt.SetValue then opt:SetValue(api.getEnabled(), true) end
		end)
	end
	local function leaveGame()
		local ok = pcallFn(function() game:Shutdown() end)
		if not ok then pcallFn(function() context.player:Kick("Left via Alt Control") end) end
	end
	local function handleCommand(data)
		local action = data.action
		if action == "start" then
			api.setEnabled(true)
			syncFarmToggle()
		elseif action == "stop" then
			api.setEnabled(false)
			syncFarmToggle()
		elseif action == "tp_sub" then
			teleportToPlace(context, 80469437126309)
		elseif action == "tp_normal" then
			teleportToPlace(context, 142823291)
		elseif action == "exit" then
			leaveGame()
		elseif action == "exec" and type(data.code) == "string" then
			local code = data.code
			taskSpawn(function()
				local fn = loadstring(code)
				if fn then pcallFn(fn) end
			end)
		end
	end
	local function handleMessage(text)
		if text == "pong" then return end
		local ok, data = pcallFn(function() return http:JSONDecode(text) end)
		if not ok or type(data) ~= "table" or type(data.type) ~= "string" then return end
		local kind = data.type
		if kind == "reply" then
			if data.ok then
				local replyData = data.data or {}
				if state.pendingAuth == "leave" then
					state.pendingAuth = nil
					teardownToLogin(nil)
					return
				end
				if state.pendingAuth and (state.pendingAuth == "create" or state.pendingAuth == "join" or state.pendingAuth == "resume") then
					state.pendingAuth = nil
					onAuthed(replyData)
					return
				end
				if replyData.members then
					state.members = replyData.members
					refreshMembers()
				end
				if replyData.kicked then requestMembers() end
			else
				local err = tostringFn(data.error or "error")
				local wasPending = state.pendingAuth
				state.pendingAuth = nil
				if wasPending == "resume" then
					teardownToLogin(I18N.tr("Error") .. ": " .. err)
				else
					setStatus(I18N.tr("Error") .. ": " .. err)
				end
			end
		elseif kind == "webhook" then
			if type(data.url) == "string" then state.webhookUrl = data.url end
			state.webhookOn = data.on == true
			state.webhookEvery = math.clamp(math.floor(tonumber(data.every) or 10), 1, 60)
			saveCredentials()
			pcallFn(function()
				local urlOpt = UbunLuaU.Options["AF_AltWebhookURL"]
				if urlOpt and urlOpt.SetValue then urlOpt:SetValue(state.webhookUrl, true) end
				local onOpt = UbunLuaU.Options["AF_AltWebhookOn"]
				if onOpt and onOpt.SetValue then onOpt:SetValue(state.webhookOn, true) end
				local everyOpt = UbunLuaU.Options["AF_AltWebhookEvery"]
				if everyOpt and everyOpt.SetValue then everyOpt:SetValue(state.webhookEvery, true) end
			end)
		elseif kind == "progress" then
			state.progress[data.username] = data.progress
			if state.selected == data.username then refreshProgress() end
		elseif kind == "command" then
			handleCommand(data)
		elseif kind == "kicked" then
			teardownToLogin(I18N.tr("Kicked from group") .. (data.by and " by " .. data.by or ""))
		elseif kind == "leader_changed" then
			if data.username == state.username and not state.isLeader then
				state.isLeader = true
				destroySection(state.ui.controlSection)
				destroySection(state.ui.progressSection)
				destroySection(state.ui.actionsSection)
				destroySection(state.ui.webhookSection)
				state.ui.controlSection, state.ui.progressSection, state.ui.actionsSection, state.ui.webhookSection = nil, nil, nil, nil
				buildControl()
			end
			requestMembers()
		elseif kind == "member_joined" or kind == "member_left" or kind == "member_online" or kind == "member_offline" then
			requestMembers()
		end
	end
	local connectAlt
	local function scheduleReconnect()
		if not state.running then return end
		taskDelay(backoff, connectAlt)
		backoff = math.min(backoff * 2, 60)
	end
	connectAlt = function()
		if not state.running then return end
		if type(WebSocket) ~= "table" or type(WebSocket.connect) ~= "function" then return end
		local ok, result = pcallFn(WebSocket.connect, "ws://78.154.103.34:13710/server/connect")
		if not ok then scheduleReconnect(); return end
		socket = result
		local thisSocket = socket
		state.connected = true
		socket.OnMessage:Connect(function(text)
			if socket ~= thisSocket then return end
			backoff = 2
			handleMessage(text)
		end)
		socket.OnClose:Connect(function()
			if socket ~= thisSocket then return end
			socket = nil
			state.connected = false
			state.authed = false
			scheduleReconnect()
		end)
		if state.token then
			state.pendingAuth = "resume"
			sendTable({type = "resume", token = state.token})
		end
	end
	taskSpawn(function()
		while state.running do
			if socket then pcallFn(function() socket:Send("ping") end) end
			taskWait(15)
		end
	end)
	taskSpawn(function()
		local lastSent = ""
		local ticks = 0
		while state.running do
			taskWait(5)
			if state.authed then
				ticks += 1
				local prog = ownProgress()
				local encoded = http:JSONEncode(prog)
				if encoded ~= lastSent or ticks >= 6 then
					lastSent = encoded
					ticks = 0
					sendTable({type = "progress", session = prog.session, total = prog.total, rate = prog.rate,
						bag = prog.bag, status = prog.status, method = prog.method, farming = prog.farming})
				end
				if state.selected == state.username then refreshProgress() end
			end
		end
	end)
	taskSpawn(function()
		local lastSent = 0
		while state.running do
			taskWait(5)
			if state.webhookOn and state.authed and state.isLeader then
				if clock() - lastSent >= (state.webhookEvery or 10) * 60 then
					lastSent = clock()
					AltControl.sendGroupReport(state, context)
				end
			else
				lastSent = clock()
			end
		end
	end)
	taskSpawn(connectAlt)
	buildLogin = function(statusText)
		local owner = section(altTab, "Login")
		state.ui.loginSection = owner
		local groupInput = owner:AddInput("AF_AltGroup", {Title = I18N.tr("Group"), Placeholder = I18N.tr("Group name"), Default = state.group or ""})
		local usernameInput = owner:AddInput("AF_AltUsername", {Title = I18N.tr("Username"), Placeholder = I18N.tr("Username"), Default = state.username or context.player.Name})
		local passwordInput = owner:AddInput("AF_AltPassword", {Title = I18N.tr("Password"), Placeholder = I18N.tr("Password (min 8 characters)")})
		state.ui.loginStatus = owner:AddLabel(statusText or "")
		owner:AddButtonGroup({Buttons = {
			{Title = I18N.tr("Create Group"), Callback = function()
				if not state.connected then setStatus(I18N.tr("Not connected")); return end
				if groupInput.Value == "" or usernameInput.Value == "" or passwordInput.Value == "" then
					setStatus(I18N.tr("Fill in all fields"))
					return
				end
				state.pendingAuth = "create"
				sendTable({type = "create", group = groupInput.Value, username = usernameInput.Value, password = passwordInput.Value})
			end},
			{Title = I18N.tr("Join Group"), Callback = function()
				if not state.connected then setStatus(I18N.tr("Not connected")); return end
				if groupInput.Value == "" or usernameInput.Value == "" or passwordInput.Value == "" then
					setStatus(I18N.tr("Fill in all fields"))
					return
				end
				state.pendingAuth = "join"
				sendTable({type = "join", group = groupInput.Value, username = usernameInput.Value, password = passwordInput.Value})
			end},
		}})
	end
	buildControl = function()
		local owner = section(altTab, "Group")
		state.ui.controlSection = owner
		state.ui.dropdown = owner:AddDropdown("AF_AltUsers", {Title = I18N.tr("Users"), Values = {"-"}, Default = "-", OptionImage = function(label)
				local byLabel = state.ui.nameByLabel
				local uname = byLabel and byLabel[label]
				local id = uname and state.userIds[uname]
				if id then return "rbxthumb://type=AvatarHeadShot&id=" .. id .. "&w=48&h=48" end
			end,
			Callback = function(label)
				local byLabel = state.ui.nameByLabel
				state.selected = byLabel and byLabel[label] or nil
				refreshProgress()
			end})
		state.ui.controlStatus = owner:AddLabel("")
		local progressOwner = section(altTab, "Farm Progress")
		state.ui.progressSection = progressOwner
		local progressRows = {}
		for _, name in ipairs({"Selected", "Status", "Session", "Total", "Rate", "Bag", "Method"}) do
			local row = progressOwner:AddLabel("<b>" .. I18N.tr(name) .. ":</b> -")
			row._name = I18N.tr(name)
			progressRows[name] = row
		end
		state.ui.progressRows = progressRows
		local actions = section(altTab, "Actions")
		state.ui.actionsSection = actions
		actions:AddButtonGroup({Buttons = {
			{Title = I18N.tr("Start Farming"), Callback = function() AltControl.sendCommand(state, "start") end},
			{Title = I18N.tr("Stop Farming"), Callback = function() AltControl.sendCommand(state, "stop") end},
		}})
		actions:AddButtonGroup({Buttons = {
			{Title = I18N.tr("Teleport to HvH Servers"), Callback = function() AltControl.sendCommand(state, "tp_sub") end},
			{Title = I18N.tr("TP To Normal MM2"), Callback = function() AltControl.sendCommand(state, "tp_normal") end},
		}})
		button(actions, "Exit out of Game", nil, function() AltControl.sendCommand(state, "exit") end, "Danger")
		actions:AddDivider()
		local codeInput = actions:AddInput("AF_AltExec", {Title = I18N.tr("Code"), Placeholder = "print('hello')"})
		button(actions, "Execute Code", nil, function()
			if codeInput.Value ~= "" then AltControl.sendCommand(state, "exec", codeInput.Value) end
		end, "Danger")
		actions:AddDivider()
		local memberButtons = {}
		if state.isLeader then
			table.insert(memberButtons, {Title = I18N.tr("Kick out of Group"), Style = "Danger", Callback = function()
				if not state.selected then setStatus(I18N.tr("Select a user first")); return end
				confirmDialog(I18N.tr("Kick out of Group"), string.format(I18N.tr("Kick %s out of the group?"), state.selected), I18N.tr("Kick out of Group"), function()
					sendTable({type = "kick", target = state.selected})
				end)
			end})
		end
		table.insert(memberButtons, {Title = I18N.tr("Leave Group"), Callback = function()
			confirmDialog(I18N.tr("Leave Group"), I18N.tr("Leave the group?"), I18N.tr("Leave Group"), function()
				state.pendingAuth = "leave"
				sendTable({type = "leave"})
			end)
		end})
		actions:AddButtonGroup({Buttons = memberButtons})
		local function syncWebhook()
			if state.authed and state.isLeader then
				sendTable({type = "webhook", url = state.webhookUrl, on = state.webhookOn, every = state.webhookEvery})
			end
		end
		local webhookOwner = section(altTab, "Group Webhook")
		state.ui.webhookSection = webhookOwner
		local urlInput = webhookOwner:AddInput("AF_AltWebhookURL", {Title = I18N.tr("Webhook URL"), Placeholder = "https://discord.com/api/webhooks/...", Default = state.webhookUrl, Finished = true})
		urlInput:OnChanged(function(value)
			state.webhookUrl = tostringFn(value or ""):gsub("^%s+", ""):gsub("%s+$", "")
			state.saveCredentials()
			syncWebhook()
		end)
		toggle(webhookOwner, "AltWebhookOn", "Send Group Reports", nil, state.webhookOn, function(value)
			state.webhookOn = not not value
			state.saveCredentials()
			syncWebhook()
		end)
		webhookOwner:AddSlider("AF_AltWebhookEvery", {Title = I18N.tr("Every"), Min = 1, Max = 60, Default = state.webhookEvery, Increment = 1, Suffix = " min", Finished = true, Callback = function(value)
			state.webhookEvery = math.clamp(math.floor(tonumber(value) or 10), 1, 60)
			state.saveCredentials()
			syncWebhook()
		end})
		button(webhookOwner, "Send Test Report", nil, function()
			state.webhookUrl = tostringFn(urlInput.Value or ""):gsub("^%s+", ""):gsub("%s+$", "")
			AltControl.sendGroupReport(state, context)
		end)
		refreshMembers()
		refreshProgress()
	end
	state.sendTable = sendTable
	state.saveCredentials = saveCredentials
	state.ownProgress = ownProgress
	buildLogin(nil)
	return state, function()
		state.running = false
		if socket then pcallFn(function() socket:Close() end) end
	end
end

function AltControl.sendCommand(state, action, code)
	if not state.authed then
		local label = state.ui.controlStatus or state.ui.loginStatus
		if label then label:SetText(escape(I18N.tr("Not connected"))) end
		return
	end
	if not state.selected then
		local label = state.ui.controlStatus or state.ui.loginStatus
		if label then label:SetText(escape(I18N.tr("Select a user first"))) end
		return
	end
	local target = state.isLeader and state.selected or state.username
	local msg = {type = "command", action = action, target = target}
	if code then msg.code = code end
	state.sendTable(msg)
end

function AltControl.sendGroupReport(state, context)
	local environment = context.environment
	if not FarmRuntime.Webhook.valid(state.webhookUrl) then
		notify(I18N.tr("Invalid webhook URL"), "error")
		return
	end
	local fields = {}
	for index, member in ipairs(state.members) do
		if index > 24 then break end
		local prog = member.username == state.username and state.ownProgress(state) or state.progress[member.username]
		local value = prog and (I18N.tr("Session") .. ": " .. tostringFn(prog.session) .. "\n" .. I18N.tr("Total") .. ": " .. tostringFn(prog.total)
			.. "\n" .. I18N.tr("Rate") .. ": " .. tostringFn(prog.rate) .. "/min · " .. I18N.tr("Bag") .. ": " .. (prog.bag ~= "" and prog.bag or "-")
			.. "\n" .. I18N.tr(({farming = "Farming", waiting = "Waiting", spectating = "Spectating", full = "Full bag"})[prog.status] or tostringFn(prog.status)) .. (prog.method ~= "" and " · " .. tostringFn(prog.method) or "")) or "-"
		if not member.online then value ..= "\n(offline)" end
		fields[#fields + 1] = {name = string.sub(member.username, 1, 32), value = string.sub(value, 1, 256), inline = true}
	end
	if #state.members > 24 then
		fields[#fields + 1] = {name = "+" .. tostringFn(#state.members - 24) .. " " .. I18N.tr("more"), value = "-", inline = true}
	end
	local embed = {
		author = {name = "Murder Mystery 2 | skidaf", icon_url = FarmRuntime.Webhook.icons.mm2},
		title = I18N.tr("Alt Control Report"),
		description = I18N.tr("**Group**") .. " `" .. tostringFn(state.group or "-") .. "`",
		color = 16104778,
		thumbnail = {url = FarmRuntime.Webhook.icons.coin},
		fields = fields,
		timestamp = environment.DateTime.now():ToIsoDate(),
	}
	local request = environment.syn and environment.syn.request or environment.http_request or environment.request
		or environment.http and environment.http.request
	if type(request) ~= "function" then
		notify(I18N.tr("Error") .. ": " .. I18N.tr("no http"), "error")
		return
	end
	local body = http:JSONEncode({username = "Auto Farm Notify", avatar_url = FarmRuntime.Webhook.icons.mm2, embeds = {embed}})
	local ok, response = pcallFn(request, {Url = state.webhookUrl, Method = "POST",
		Headers = {["Content-Type"] = "application/json"}, Body = body})
	local status = ok and type(response) == "table" and tonumberFn(response.StatusCode or response.status) or 0
	if ok and status >= 200 and status < 300 then
		notify(I18N.tr("Sent"), "success")
	else
		notify(string.format(I18N.tr("Send failed: %s"), tostringFn(not ok and response or status)), "error")
	end
end

local farmState, _, farmApi, stopFarm = FarmRuntime.install(context)
coinTab:AddGUI()
local counterLabel = coinTab:AddLabel(I18N.tr("Players Online") .. ": 0")
counterLabel:SetVisible(false)
local stopUserCounter = UserCounter.install(counterLabel)
coinTab:AddDivider()
FarmRuntime.controls(context, farmApi)
local eventFarm, stopEventFarm = EventFarm.install(context)
EventFarm.controls(context, eventFarm)
local roleFarm, stopRoleFarm = RoleFarm.install(context)
RoleFarm.controls(context, roleFarm)
local boxes, stopBoxes = BoxFarm.install(context)
BoxFarm.controls(context, boxes)
context.window = Window
local _, stopWebhook = FarmRuntime.Webhook.install(context)

local voteGui = Instance.new("ScreenGui")
voteGui.Name = voteRandomName()
voteGui.ResetOnSpawn = false
if not pcallFn(function() voteGui.Parent = game:GetService("CoreGui") end) then
	voteGui.Parent = players.LocalPlayer:WaitForChild("PlayerGui")
end
local voteContext = table.clone(context)
voteContext.window = {Gui = voteGui, OverlayScale = 1}
voteContext.inputService = game:GetService("UserInputService")
voteContext.tweenService = game:GetService("TweenService")
voteContext.applyHooks = {}
local voteState, stopMapVote = ServerIdentity.MapVote.install(voteContext)
MapVoteControls(voteContext, voteState)
local coinAura = CoinAura.install(context, farmState)
CoinAura.controls(context, coinAura)
local antiAfk, stopAntiAfk = AntiAFK.install(context)
AntiAFK.controls(context, antiAfk)
local altControl, stopAltControl = AltControl.install(context, farmApi)

Window:AddSettingsTab({Title = I18N.tr("Configurations"), Icon = 9405931578})
UbunLuaU:LoadAutoload()

UbunLuaU:OnUnload(function()
	alive = false
	if getgenv().__skidafAutoFarmStandalone == singleton then getgenv().__skidafAutoFarmStandalone = nil end
	pcallFn(FarmRuntime.applyPerformance, context, farmState, false)
	pcallFn(stopFarm)
	pcallFn(stopEventFarm)
	pcallFn(stopRoleFarm)
	pcallFn(stopBoxes)
	pcallFn(stopWebhook)
	pcallFn(stopUserCounter)
	pcallFn(stopAntiAfk)
	pcallFn(stopAltControl)
	pcallFn(stopMapVote)
	pcallFn(function() voteGui:Destroy() end)
	for _, connection in ipairs(connections) do
		pcallFn(function() connection:Disconnect() end)
	end
end)

singleton = {
	window = Window,
	context = context,
	api = farmApi,
	stop = function()
		UbunLuaU:Destroy()
	end,
}
getgenv().__skidafAutoFarmStandalone = singleton
return singleton
