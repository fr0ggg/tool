--[[
	SCENA: gli attrezzi per scrivere le MOSSE FIRMA degli oggetti stella (cartella Server/Firme).

	Una mossa firma e' un ModuleScript in Server/Firme che si chiama come l'id della voce
	(es. Firme/casa). Se c'e', prende il posto della firma semplice in Server/Signatures.
	Ritorna una funzione che riceve G e S e restituisce una firma, nello stesso formato di Signatures
	(tutti i campi facoltativi):

	  return function(G, S)
	  	return {
	  		route = "custom",                        -- "creature" | "weapon" | "power" | "object" | "big" | "custom"
	  		custom = function(rec, spot, dir) end,   -- route "custom": fa tutto da sola
	  		onSpawn = function(rec) end,             -- dopo lo spawn normale (creature, oggetti, cose dal cielo)
	  		onUnit = function(u, rec) end,           -- per ogni unita': qui si mette u.special
	  		onLand = function(rec, unit) end,        -- cose che cadono dal cielo: all'atterraggio
	  		onEnd = function(rec) end,               -- quando l'idea sparisce
	  		replaceUse = function(ps, item, w) return true end, -- arma: al posto del colpo normale
	  		onUse = function(ps, item, w) end,       -- arma/potere: dopo il colpo (w.n = numero del colpo)
	  	}
	  end
	  u.special = { every = 5, range = 30, pause = 0.8, fn = function(u, target, dist) return true end }

	rec: rec.ps (giocatore: rec.ps.unit = la sua unita'), rec.item, rec.units, rec.alive, rec.expires.
	Regole PvP: ogni colpo ha un avviso visibile >= 0,5 s; tutti i danni passano { bag = rec } (tetto S.CAP
	per idea); niente task.wait/wait (S.seq, S.anim, G.after); controllare S.alive(rec) nei cicli;
	usare item.d, item.colors, item.size, item.fx cosi' i modificatori contano ancora.
	Se la firma da' errore, il gioco lo segnala e continua.

	Attrezzi (S.*):
	  tempo      S.seq({ {0, fn}, {0.4, fn}, ... })      passi a tempi fissi (secondi dall'inizio)
	             S.anim(durata, function(a, dt) end, fine) a va da 0 a 1; ritorna una maniglia :stop()
	             S.loop(function(dt, t) return false end) gira ogni frame finche' non ritorna false
	             S.ease.out(a) .inOut .back .bounce .elastic
	  posti      S.aim(u, aim, maxDist)  punto mirato   S.dir(u, aim) direzione piatta verso la mira
	             S.front(u, dist)  punto davanti        S.ground(pos)  S.enemy(u, raggio) nemico piu' vicino
	             S.face(pos, dir)  CFrame che guarda in dir
	  modelli    S.model(item, opts)  modello dell'oggetto (opts.scale, opts.height)
	             S.prop("chair", "", { Color3... }, altezza)  oggetto di scena da qualsiasi ricetta di Modelli/Elenco
	             S.place(model, cf)   S.cf(model)   S.height(model)
	             S.part{ size=, cf=, color=, mat=, shape="Ball"/"Cylinder"/"Wedge", transp=, neon=, life= }
	             S.fly(obj, da, a, tempo, arco, fine)  vola ad arco (obj = Model o Part)
	             S.legs(model, { n = 2|4, len, color }) aggiunge gambe che camminano: ritorna un "camminatore"
	               w:go(pos, velocita', fine)  w:stop()  w:hop(altezza)  w.model
	             S.lid(model, { size, pos, color, hinge, axis = "x"|"y"|"z" }) coperchio/anta che si apre: c:open(t, gradi) c:close(t)
	             S.pose(model, "Jaw", CFrame.Angles(...), tempo)  muove un giunto della creatura (Head, Jaw, Tail, WingL...)
	             S.spin(obj, giri, tempo)  S.grow(model, da, a, tempo)  S.fade(obj, tempo)  S.remove(obj, dopo)
	  testi      S.say(cosa, "MUUU!", colore, tempo)   fumetto sopra un modello/parte/posizione (solo testi del gioco)
	  colpi      S.hit(u, pos, raggio, danno, { fx, knock, stun })     area
	             S.hitOne(u, bersaglio, danno, opts)                    un solo bersaglio
	             S.sweep(u, a, b, raggio, danno, opts, visti)           tratto percorso (cose veloci)
	             S.cone(u, da, dir, portata, gradi, danno, opts)        cono
	             S.line(u, a, b, largo, danno, opts)                    linea
	             S.boom(u, pos, raggio, danno, opts)                    esplosione (con effetto)
	             S.status(bersaglio, "stun"/"freeze"/"burn"/"slow"/"sleep"/"confuse"..., secondi)
	             S.shoot(u, { pos, vel, dmg, radius, gravity, visual, fx, onHit })  proiettile
	  cavalcare  S.ride(u, part_o_modello, secondi) il giocatore sta sopra la cosa che si muove   S.unride(u)
	  creature   S.hold(me, secondi) ferma una creatura durante una mossa   S.release(me)
	  alleati    S.summon(u, item, { pos, hp, dmg, speed, atk, life, scale, model, rec })  ritorna l'alleato
	  avviso     S.warn(pos, raggio, secondi, colore)   S.mul(item) moltiplicatore dei modificatori (danni base x S.mul)
	  idea       S.owner(rec) unita' del creatore   S.alive(rec)   S.realPlayer(u) (nil per i bot)
	  effetti    S.fx(nome, dati)   (vedi Client/Fx: boom, quake, bolt, swing, cone, spawn, poof, nova...)
	             S.shake(pos, forza)   S.flash(pos, colore, raggio)
	             S.show(tipo, dove, { tx, c, c2, n, r, dur, mode, size }) evento di scena del client: confetti, label
	               ("BONK!"), count (conto alla rovescia, n, tx finale), meter, bubble, glyphs, screen, holo, rainbow,
	               firework, sparkle, smoke, ring, spot, bolt, tint, glitch, props, beamto, flash, shake
	               (elenco con i campi in Client/ArenaIdeeClient/Scena.luau)
	  cinema     S.cine(u, { shots = { { from = Vector3, at = Vector3, t = 1.2, fov = 60 }, ... }, title = "TESTO" })
	               solo per chi crea l'idea (non i bot); al massimo una ogni 15 s, max 2,2 s; intanto non prende danni
	             S.title(u, "TESTO", colore)   scritta grande a centro schermo per chi usa l'oggetto
	  base       S.base(u, item, aim, ps)   il comportamento normale dell'oggetto (per fare "normale + tocco unico")
]]

local Scena = {}
local S = Scena
local G

local Debris = game:GetService("Debris")

local UP = Vector3.new(0, 1, 0)
local CINE_GAP = 15

function Scena.init(g)
	G = g
end

---------------------------------------------------------------------
-- tempo
---------------------------------------------------------------------
S.ease = {}
function S.ease.lin(a)
	return a
end
function S.ease.out(a)
	return 1 - (1 - a) * (1 - a)
end
function S.ease.inOut(a)
	if a < 0.5 then
		return 2 * a * a
	end
	return 1 - ((-2 * a + 2) ^ 2) / 2
end
function S.ease.back(a)
	local c1 = 1.70158
	local c3 = c1 + 1
	return 1 + c3 * (a - 1) ^ 3 + c1 * (a - 1) ^ 2
end
function S.ease.bounce(a)
	local n1, d1 = 7.5625, 2.75
	if a < 1 / d1 then
		return n1 * a * a
	elseif a < 2 / d1 then
		a = a - 1.5 / d1
		return n1 * a * a + 0.75
	elseif a < 2.5 / d1 then
		a = a - 2.25 / d1
		return n1 * a * a + 0.9375
	end
	a = a - 2.625 / d1
	return n1 * a * a + 0.984375
end
function S.ease.elastic(a)
	if a <= 0 or a >= 1 then
		return a
	end
	return 2 ^ (-10 * a) * math.sin((a * 10 - 0.75) * (2 * math.pi) / 3) + 1
end

function S.seq(steps)
	for i = 1, #steps do
		local st = steps[i]
		local t, fn = st[1], st[2]
		if type(t) == "number" and type(fn) == "function" then
			if t <= 0 then
				local ok, err = pcall(fn)
				if not ok then
					G.report("mossa firma (passo)", err)
				end
			else
				G.after(t, function()
					local ok, err = pcall(fn)
					if not ok then
						G.report("mossa firma (passo)", err)
					end
				end, "firma")
			end
		end
	end
end

function S.anim(duration, fn, done)
	local h = { stopped = false }
	function h:stop()
		self.stopped = true
	end
	duration = math.max(0.01, duration or 1)
	local t = 0
	G.step(function(dt)
		if h.stopped then
			return false
		end
		t = t + dt
		local a = math.min(1, t / duration)
		local ok, err = pcall(fn, a, dt)
		if not ok then
			G.report("mossa firma (animazione)", err)
			return false
		end
		if a >= 1 then
			if done then
				local ok2, err2 = pcall(done)
				if not ok2 then
					G.report("mossa firma (fine animazione)", err2)
				end
			end
			return false
		end
		return true
	end, "firma")
	return h
end

function S.loop(fn, maxTime)
	local t = 0
	maxTime = maxTime or 30
	G.step(function(dt)
		t = t + dt
		if t > maxTime then
			return false
		end
		local ok, res = pcall(fn, dt, t)
		if not ok then
			G.report("mossa firma (ciclo)", res)
			return false
		end
		return res ~= false
	end, "firma")
end

---------------------------------------------------------------------
-- posti
---------------------------------------------------------------------
function S.aim(u, aim, maxDist)
	return G.aimPoint(u, aim, maxDist or 60)
end

function S.dir(u, aim)
	local p = G.pos(u)
	if aim and aim.pos then
		local d = G.flatDir(p, aim.pos)
		if d.Magnitude > 0.01 then
			return d
		end
	end
	local look = u.root and u.root.CFrame.LookVector or Vector3.new(0, 0, -1)
	look = Vector3.new(look.X, 0, look.Z)
	if look.Magnitude < 0.01 then
		return Vector3.new(0, 0, -1)
	end
	return look.Unit
end

function S.front(u, dist, aim)
	return G.ground(G.pos(u) + S.dir(u, aim) * (dist or 6))
end

function S.ground(pos)
	return G.ground(pos)
end

function S.enemy(u, radius)
	local e = G.nearestEnemy(u.team, G.pos(u), radius or 80)
	return e
end

function S.face(pos, dir)
	dir = Vector3.new(dir.X, 0, dir.Z)
	if dir.Magnitude < 0.01 then
		dir = Vector3.new(0, 0, -1)
	end
	return CFrame.lookAt(pos, pos + dir.Unit)
end

---------------------------------------------------------------------
-- modelli e parti
---------------------------------------------------------------------
function S.model(item, opts)
	local m = G.Models.make(item, opts)
	m.Parent = G.Folders.Objects
	return m
end

-- un oggetto di scena da una ricetta qualsiasi (S.prop("chair", "", {Color3...}, 3)): mobili che volano, sassi, ecc.
function S.prop(recipe, variant, colors, height)
	local e = G.Elenco[recipe]
	local natural = (e and e[2]) or 3
	colors = colors or {}
	local c1 = colors[1] or Color3.fromRGB(200, 200, 200)
	local fake = {
		id = "_scena_" .. tostring(recipe),
		kind = "prop",
		model = recipe,
		variant = variant or "",
		height = natural,
		size = 1,
		colors = { c1, colors[2] or c1, colors[3] or colors[2] or c1 },
	}
	local m = G.Models.make(fake, { height = height or natural })
	m.Parent = G.Folders.Objects
	return m
end

function S.place(obj, cf)
	if obj:IsA("Model") then
		G.Models.place(obj, cf)
	else
		obj.CFrame = cf
	end
end

function S.cf(obj)
	if obj:IsA("Model") then
		if obj.PrimaryPart then
			return obj.PrimaryPart.CFrame
		end
		return obj:GetPivot()
	end
	return obj.CFrame
end

function S.height(model)
	return model:GetAttribute("Height") or 4
end

function S.part(spec)
	spec = spec or {}
	local p
	if spec.shape == "Wedge" then
		p = Instance.new("WedgePart")
	else
		p = Instance.new("Part")
		if spec.shape == "Ball" then
			p.Shape = Enum.PartType.Ball
		elseif spec.shape == "Cylinder" then
			p.Shape = Enum.PartType.Cylinder
		end
	end
	p.Name = spec.name or "Scena"
	p.Size = spec.size or Vector3.new(1, 1, 1)
	p.CFrame = spec.cf or CFrame.new(spec.pos or Vector3.new())
	p.Color = spec.color or Color3.fromRGB(200, 200, 200)
	if spec.neon then
		p.Material = Enum.Material.Neon
	elseif spec.mat and Enum.Material[spec.mat] then
		p.Material = Enum.Material[spec.mat]
	else
		p.Material = Enum.Material.SmoothPlastic
	end
	p.Transparency = spec.transp or 0
	p.Anchored = true
	p.CanCollide = spec.solid == true
	p.CanQuery = spec.solid == true
	p.CanTouch = false
	p.CastShadow = spec.shadow ~= false
	p.Parent = spec.parent or G.Folders.Objects
	if spec.life then
		Debris:AddItem(p, spec.life)
	end
	return p
end

function S.remove(obj, after)
	if obj then
		Debris:AddItem(obj, after or 0)
	end
end

-- vola ad arco da "from" a "to" (Vector3) in "time" secondi; arc = altezza dell'arco
function S.fly(obj, from, to, time, arc, done, spin)
	arc = arc or 0
	local dir = to - from
	local flat = Vector3.new(dir.X, 0, dir.Z)
	local face = flat.Magnitude > 0.01 and flat.Unit or Vector3.new(0, 0, -1)
	return S.anim(time or 1, function(a)
		if not obj.Parent then
			return
		end
		local p = from:Lerp(to, a) + UP * (arc * 4 * a * (1 - a))
		local cf = CFrame.lookAt(p, p + face)
		if spin then
			cf = cf * CFrame.Angles(spin * a * math.pi * 2, 0, 0)
		end
		S.place(obj, cf)
	end, done)
end

function S.spin(obj, turns, time, axis)
	local base = S.cf(obj)
	return S.anim(time or 1, function(a)
		if not obj.Parent then
			return
		end
		local ang = (turns or 1) * math.pi * 2 * a
		local rot
		if axis == "x" then
			rot = CFrame.Angles(ang, 0, 0)
		elseif axis == "z" then
			rot = CFrame.Angles(0, 0, ang)
		else
			rot = CFrame.Angles(0, ang, 0)
		end
		S.place(obj, CFrame.new(S.cf(obj).Position) * (base - base.Position) * rot)
	end)
end

-- cambia grandezza a un modello (ScaleTo) gradualmente
function S.grow(model, from, to, time, done)
	if not model:IsA("Model") then
		return
	end
	local ok0 = pcall(function()
		model:ScaleTo(math.max(0.05, from))
	end)
	if not ok0 then
		return
	end
	return S.anim(time or 0.5, function(a)
		if model.Parent then
			pcall(function()
				model:ScaleTo(math.max(0.05, from + (to - from) * S.ease.back(a)))
			end)
		end
	end, done)
end

function S.fade(obj, time, done)
	local parts = {}
	if obj:IsA("BasePart") then
		parts[1] = { obj, obj.Transparency }
	end
	for _, d in ipairs(obj:GetDescendants()) do
		if d:IsA("BasePart") and d.Transparency < 1 then
			parts[#parts + 1] = { d, d.Transparency }
		end
	end
	return S.anim(time or 0.5, function(a)
		for i = 1, #parts do
			local p = parts[i]
			if p[1].Parent then
				p[1].Transparency = p[2] + (1 - p[2]) * a
			end
		end
	end, function()
		if done then
			done()
		else
			obj:Destroy()
		end
	end)
end

-- gambe che camminano attaccate a un modello (case, frigoriferi, banane...)
function S.legs(model, opts)
	opts = opts or {}
	local n = opts.n or 2
	local h = S.height(model)
	local len = opts.len or math.clamp(h * 0.5, 1.5, 8)
	local thick = opts.thick or math.clamp(len * 0.18, 0.3, 1.6)
	local color = opts.color or Color3.fromRGB(255, 200, 60)
	local width = opts.width or math.clamp(h * 0.35, 0.8, 6)
	local legs = {}
	local feet = {}
	local offs = {}
	if n >= 4 then
		offs = { Vector3.new(-width, 0, -width * 0.8), Vector3.new(width, 0, -width * 0.8), Vector3.new(-width, 0, width * 0.8), Vector3.new(width, 0, width * 0.8) }
	else
		offs = { Vector3.new(-width * 0.6, 0, 0), Vector3.new(width * 0.6, 0, 0) }
	end
	for i = 1, #offs do
		legs[i] = S.part({ size = Vector3.new(thick, len, thick), color = color, mat = opts.mat or "SmoothPlastic", name = "Gamba" })
		feet[i] = S.part({ size = Vector3.new(thick * 2.2, thick * 0.7, thick * 2.8), color = opts.foot or color, name = "Piede" })
	end
	local w = { model = model, legs = legs, phase = 0, base = S.cf(model), lift = len, moving = false, alive = true, hopY = 0 }
	-- il modello sta sopra le gambe
	local start = S.cf(model)
	S.place(model, start + UP * len)
	w.base = S.cf(model)
	local function update(dt)
		if not w.alive or not model.Parent then
			for i = 1, #legs do
				if legs[i].Parent then
					legs[i]:Destroy()
					feet[i]:Destroy()
				end
			end
			return false
		end
		local cf = S.cf(model)
		local root = cf - cf.Position
		local hip = cf.Position
		if w.moving then
			w.phase = w.phase + dt * (opts.stride or 10)
		end
		for i = 1, #legs do
			local o = offs[i]
			local sw = w.moving and math.sin(w.phase + (i % 2) * math.pi) * 0.5 or 0
			local top = hip + root:VectorToWorldSpace(Vector3.new(o.X, 0.1, o.Z))
			local footPos = top + root:VectorToWorldSpace(Vector3.new(0, -len, sw * len * 0.8))
			footPos = Vector3.new(footPos.X, math.max(footPos.Y, top.Y - len - w.hopY), footPos.Z)
			local mid = (top + footPos) / 2
			local l = (top - footPos).Magnitude
			legs[i].Size = Vector3.new(thick, l, thick)
			legs[i].CFrame = CFrame.lookAt(mid, footPos) * CFrame.Angles(math.pi / 2, 0, 0)
			feet[i].CFrame = CFrame.new(footPos) * root * CFrame.new(0, thick * 0.3, -thick * 0.6)
		end
		return true
	end
	G.step(update, "gambe")
	function w:go(pos, speed, done)
		self.moving = true
		speed = speed or 22
		local token = {}
		self.token = token
		local target = G.ground(pos) + UP * len
		S.loop(function(dt)
			if self.token ~= token or not self.alive or not model.Parent then
				return false
			end
			local cur = S.cf(model).Position
			local d = Vector3.new(target.X - cur.X, 0, target.Z - cur.Z)
			if d.Magnitude < 1 then
				self.moving = false
				if done then
					done()
				end
				return false
			end
			local step = math.min(d.Magnitude, speed * dt)
			local nxt = cur + d.Unit * step
			local bob = math.abs(math.sin(self.phase)) * len * 0.12
			local gy = G.ground(nxt).Y + len + bob
			nxt = Vector3.new(nxt.X, gy, nxt.Z)
			S.place(model, CFrame.lookAt(nxt, nxt + d.Unit))
			return true
		end, 20)
	end
	function w:hop(height, time, done)
		local base = S.cf(model)
		height = height or len
		S.anim(time or 0.6, function(a)
			if model.Parent then
				local y = height * 4 * a * (1 - a)
				self.hopY = y
				S.place(model, base + UP * y)
			end
		end, function()
			self.hopY = 0
			if done then
				done()
			end
		end)
	end
	function w:stop()
		self.alive = false
	end
	return w
end

-- coperchio o porta che si apre su un cardine
function S.lid(model, opts)
	opts = opts or {}
	local size = opts.size or Vector3.new(3, 0.4, 3)
	local pos = opts.pos or Vector3.new(0, S.height(model), 0) -- relativo al Root del modello
	local hinge = opts.hinge or Vector3.new(0, 0, size.Z / 2) -- cardine relativo al centro del coperchio
	local p = S.part({ size = size, color = opts.color or Color3.fromRGB(150, 100, 60), mat = opts.mat, name = "Coperchio" })
	local c = { part = p, angle = 0 }
	local function apply()
		if not model.Parent or not p.Parent then
			return false
		end
		local base = S.cf(model) * CFrame.new(pos)
		local ang = math.rad(c.angle)
		local rot
		if opts.axis == "y" then
			rot = CFrame.Angles(0, ang, 0) -- anta/portiera che gira di lato
		elseif opts.axis == "z" then
			rot = CFrame.Angles(0, 0, ang)
		else
			rot = CFrame.Angles(ang, 0, 0)
		end
		p.CFrame = base * CFrame.new(hinge) * rot * CFrame.new(-hinge)
		return true
	end
	G.step(function()
		if not apply() then
			if p.Parent then
				p:Destroy()
			end
			return false
		end
		return true
	end, "coperchio")
	function c:open(time, deg)
		local from = self.angle
		local to = deg or (opts.deg or 110)
		S.anim(time or 0.4, function(a)
			self.angle = from + (to - from) * S.ease.back(a)
		end)
	end
	function c:close(time)
		local from = self.angle
		S.anim(time or 0.3, function(a)
			self.angle = from * (1 - a)
		end)
	end
	return c
end

-- muove un giunto (Motor6D) di una creatura cambiando C0 (si vede su tutti i client)
function S.pose(model, name, rot, time)
	local m = nil
	for _, d in ipairs(model:GetDescendants()) do
		if d:IsA("Motor6D") and d.Name == name then
			m = d
			break
		end
	end
	if not m then
		return false
	end
	if not m:GetAttribute("C0x") then
		m:SetAttribute("C0x", true)
		m:SetAttribute("BaseC0", m.C0)
	end
	local base = m:GetAttribute("BaseC0") or m.C0
	local from = m.C0
	local to = base * (rot or CFrame.new())
	S.anim(time or 0.25, function(a)
		if m.Parent then
			m.C0 = from:Lerp(to, S.ease.out(a))
		end
	end)
	return true
end

---------------------------------------------------------------------
-- testi
---------------------------------------------------------------------
function S.say(what, text, color, time)
	local adornee, pos
	if typeof(what) == "Vector3" then
		pos = what
	elseif typeof(what) == "Instance" then
		-- modello o parte gia' distrutti: niente fumetto (non e' un errore)
		if what.Parent == nil then
			return nil
		end
		if what:IsA("Model") then
			adornee = what.PrimaryPart
		elseif what:IsA("BasePart") then
			adornee = what
		end
		if adornee and adornee.Parent == nil then
			return nil
		end
	end
	local holder
	if not adornee then
		holder = S.part({ size = Vector3.new(0.2, 0.2, 0.2), pos = pos or Vector3.new(), transp = 1, life = (time or 1.6) + 0.2 })
		adornee = holder
	end
	local h = 4
	if typeof(what) == "Instance" and what:IsA("Model") then
		h = S.height(what) + 2
	end
	local bb = Instance.new("BillboardGui")
	bb.Name = "Fumetto"
	bb.Size = UDim2.new(0, 220, 0, 60)
	bb.StudsOffset = Vector3.new(0, h, 0)
	bb.AlwaysOnTop = true
	bb.MaxDistance = 220
	bb.Adornee = adornee
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.Size = UDim2.new(1, 0, 1, 0)
	l.Font = Enum.Font.FredokaOne
	l.TextScaled = true
	l.Text = tostring(text)
	l.TextColor3 = color or Color3.new(1, 1, 1)
	l.TextStrokeTransparency = 0
	l.Parent = bb
	bb.Parent = holder or adornee
	Debris:AddItem(bb, time or 1.6)
	return bb
end

---------------------------------------------------------------------
-- colpi
---------------------------------------------------------------------
-- tetto dei danni per idea: passa opts.bag = rec (o l'arma); come le firme dell'altra sessione
S.CAP = 70
local function applyOpts(u, t, dmg, opts, from)
	opts = opts or {}
	local bag = opts.bag
	if bag then
		bag.sceneDmg = bag.sceneDmg or 0
		local left = (bag.cap or S.CAP) - bag.sceneDmg
		if left <= 0 then
			dmg = 0
		elseif dmg > left then
			dmg = left
		end
	end
	local tp = G.pos(t)
	local dir = G.flatDir(from or G.pos(u), tp)
	if dmg > 0 then
		-- noChain/noExplode: gli effetti a catena di item.fx non devono superare il tetto
		local done = G.damage(u, t, dmg, { fx = opts.fx or {}, dir = dir, knock = opts.knock or 30, pos = tp, up = opts.up, noChain = bag ~= nil, noExplode = bag ~= nil }) or 0
		if bag then
			bag.sceneDmg = bag.sceneDmg + ((type(done) == "number" and done > 0) and done or dmg)
			-- per i test (pvp.js --sigs): stessi conti delle firme semplici
			local id = bag.item and bag.item.id
			local st = G.Signatures and G.Signatures.stats
			if id and st and type(done) == "number" then
				st[id] = (st[id] or 0) + done
			end
		end
	end
	-- opts.up = spinta verso l'alto in piu' (lancio in aria), anche senza danni
	if type(opts.up) == "number" and opts.up > 0 and t.alive then
		G.knock(t, Vector3.new(0, opts.up, 0))
	end
	if opts.stun then
		G.status(t, "stun", opts.stun, 1, u)
	end
	if opts.freeze then
		G.status(t, "freeze", opts.freeze, 1, u)
	end
	if opts.burn then
		G.status(t, "burn", opts.burn, 1, u)
	end
	if opts.slow then
		G.status(t, "slow", opts.slow, 0.5, u)
	end
end

-- bersagli "a cilindro": distanza in piano entro radius, in altezza tolleranza piu' larga
-- (cosi' un colpo a livello del suolo prende chi ci sta in piedi sopra: il centro e' ~3.5 piu' su)
local function cylTargets(team, pos, radius)
	local raw = G.targets(team, pos, radius + 4)
	local out = {}
	for i = 1, #raw do
		local t = raw[i].u
		local tp = G.pos(t)
		local flat = Vector3.new(tp.X - pos.X, 0, tp.Z - pos.Z).Magnitude - (t.radius or 0)
		local dy = math.abs(tp.Y - pos.Y)
		if flat <= radius and dy <= radius + 4 then
			out[#out + 1] = raw[i]
		end
	end
	return out
end
S.targets = cylTargets

function S.hit(u, pos, radius, dmg, opts)
	local list = cylTargets(u.team, pos, radius)
	local n = 0
	for i = 1, #list do
		local t = list[i].u
		if not (opts and opts.skip and opts.skip[t]) then
			applyOpts(u, t, dmg, opts, pos)
			n = n + 1
		end
	end
	return n, list
end

-- proiettili nemici in volo entro r da pos (per aspirare, parare, rimbalzare): lista di tabelle con .pos, .vel, .owner
function S.projectiles(u, pos, r)
	local P = G.Projectiles
	if not (P and P.near) then
		return {}
	end
	return P.near(pos, r, u and u.team)
end

-- toglie un proiettile in volo senza la sua esplosione finale
function S.absorb(p)
	local P = G.Projectiles
	if P and P.absorb then
		P.absorb(p)
	end
end

-- chiama fn(amount, src, info) ogni volta che l'unita' u prende danni, per dur secondi (o finche'
-- non chiami la funzione restituita). I danni sono gia' tolti quando fn parte.
function S.onHurt(u, fn, dur)
	if not u then
		return function() end
	end
	u.hurtHooks = u.hurtHooks or {}
	local h = { fn = fn, untilT = dur and (G.now() + dur) or nil }
	table.insert(u.hurtHooks, h)
	return function()
		h.dead = true
	end
end

-- colpo a un solo bersaglio (stesse opzioni di S.hit)
function S.hitOne(u, t, dmg, opts)
	if t and t.alive then
		applyOpts(u, t, dmg, opts, G.pos(u))
		return true
	end
	return false
end

-- colpi lungo un tratto percorso in un fotogramma (per cose veloci): chi e' entro "r" dal segmento a-b.
-- "seen" (tabella) evita di colpire due volte; ritorna la lista dei colpiti nuovi
function S.sweep(u, a, b, r, dmg, opts, seen)
	local out = {}
	local mid = (a + b) / 2
	local list = G.targets(u.team, mid, (b - a).Magnitude / 2 + r + 6)
	for i = 1, #list do
		local t = list[i].u
		if not (seen and seen[t]) and G.hitDist(t, a, b) <= r + (t.radius or 1) then
			if seen then
				seen[t] = true
			end
			applyOpts(u, t, dmg, opts, a)
			out[#out + 1] = t
		end
	end
	return out
end

function S.cone(u, from, dir, range, deg, dmg, opts)
	dir = Vector3.new(dir.X, 0, dir.Z)
	if dir.Magnitude < 0.01 then
		return 0
	end
	dir = dir.Unit
	local cosA = math.cos(math.rad((deg or 60) / 2))
	local list = G.targets(u.team, from, range)
	local n = 0
	for i = 1, #list do
		local t = list[i].u
		local d = G.flatDir(from, G.pos(t))
		if d:Dot(dir) >= cosA or list[i].d < 2 then
			applyOpts(u, t, dmg, opts, from)
			n = n + 1
		end
	end
	return n
end

function S.line(u, a, b, width, dmg, opts)
	local mid = (a + b) / 2
	local len = (b - a).Magnitude
	local list = G.targets(u.team, mid, len / 2 + width + 10)
	local n = 0
	for i = 1, #list do
		local t = list[i].u
		if G.hitDist(t, a, b) <= width + (t.radius or 1) then
			applyOpts(u, t, dmg, opts, a)
			n = n + 1
		end
	end
	return n
end

function S.boom(u, pos, radius, dmg, opts)
	opts = opts or {}
	if opts.bag then
		-- con il tetto: effetto + colpo d'area che passa dal tetto
		G.fx("boom", { pos = pos, r = radius, c = opts.c or G.fxColor(opts.fx, Color3.fromRGB(255, 150, 60)) })
		return S.hit(u, pos, radius, dmg, opts)
	end
	G.explode(u, pos, radius, dmg, opts)
end

function S.status(t, name, time, power, src)
	if t and t.alive then
		G.status(t, name, time, power or 1, src)
	end
end

function S.shoot(u, spec)
	spec.owner = u
	spec.team = u.team
	return G.launch(spec)
end

---------------------------------------------------------------------
-- alleati
---------------------------------------------------------------------
-- fa stare un giocatore (o un bot) in piedi sopra una cosa che si muove per "secs" secondi.
-- obj = Part o Model (con PrimaryPart). Per i giocatori lo fa il client (Motion "ride").
function S.ride(u, obj, secs)
	if not (u and u.alive and obj) then
		return
	end
	secs = math.clamp(secs or 3, 0.2, 8)
	if S.realPlayer(u) then
		G.motion(u, "ride", obj, secs)
		return
	end
	local part = obj
	if obj:IsA("Model") then
		part = obj.PrimaryPart
	end
	if not (part and u.root) then
		return
	end
	local t0 = G.now()
	G.step(function()
		if not (u.alive and part.Parent and u.root) or G.now() - t0 > secs then
			return false
		end
		u.root.CFrame = CFrame.new(part.Position + Vector3.new(0, part.Size.Y / 2 + 3, 0))
		return true
	end, "ride")
end
function S.unride(u)
	if S.realPlayer(u) then
		G.motion(u, "ride", nil, 0)
	end
end

-- tiene ferma una creatura durante una mossa (velocita' 0, niente attacchi normali); S.release la rimette com'era
function S.hold(me, secs)
	if not me or me.heldBy then
		return
	end
	me.heldBy = { speed = me.speed, hover = me.hover }
	me.speed = 0
	me.cool = math.max(me.cool or 0, G.now() + (secs or 1))
	if secs then
		G.after(secs, function()
			S.release(me)
		end, "hold")
	end
end
function S.release(me)
	if me and me.heldBy then
		me.speed = me.heldBy.speed
		me.hover = me.heldBy.hover
		me.heldBy = nil
	end
end

function S.summon(u, item, opts)
	opts = opts or {}
	-- limite di alleati: via i piu' vecchi
	if u.player and G.npcsOf and G.dismissNpc then
		local mine = G.npcsOf(u.player)
		local over = #mine + 1 - (G.Config.MaxSummons or 8)
		for i = 1, over do
			if mine[i] then
				G.dismissNpc(mine[i])
			end
		end
	end
	local npc = G.spawnNpc({
		item = item,
		model = opts.model,
		scale = opts.scale or item.size,
		pos = opts.pos or S.front(u, 6),
		team = u.team,
		owner = u.player,
		hp = opts.hp or (item.p and item.p.hp) or 120,
		dmg = opts.dmg or item.d,
		speed = opts.speed or (item.p and item.p.speed) or 18,
		atk = opts.atk or (item.p and item.p.atk) or "bite",
		fx = item.fx,
		life = opts.life or (item.p and item.p.life) or 25,
		facing = S.dir(u),
	})
	-- nel PvP: l'alleato appartiene all'idea (sparisce con lei)
	if npc and opts.rec then
		npc.rec = opts.rec
		opts.rec.units[#opts.rec.units + 1] = npc
		if G.Ideas and G.Ideas.decorate and npc.model then
			pcall(G.Ideas.decorate, npc.model, opts.rec)
		end
	end
	return npc
end

---------------------------------------------------------------------
-- effetti e cinema
---------------------------------------------------------------------
function S.fx(name, data)
	G.fx(name, data or {})
end

-- evento di scena del client (Client/Scena, gli stessi dei comportamenti): solo effetti, niente danni.
-- kind: glyphs screen label tint glitch props bolt spot ring confetti holo smoke sparkle beamto bubble
--       meter count flash shake rainbow firework
-- where: unita', Model, Part o Vector3. o: { tx, c, c2, n, r, dur, mode, size, from, h }
function S.show(kind, where, o)
	o = o or {}
	local pos, model, h = nil, nil, o.h
	if typeof(where) == "Vector3" then
		pos = where
	elseif typeof(where) == "Instance" then
		if where:IsA("Model") then
			model = where
			pos = S.cf(where).Position
			h = h or S.height(where)
		elseif where:IsA("BasePart") then
			pos = where.Position
			h = h or where.Size.Y
		end
	elseif type(where) == "table" and where.alive ~= nil then
		pos = G.pos(where)
		model = where.model
		h = h or where.height
	end
	if not pos then
		return
	end
	G.fx("bhfx", {
		k = kind, tx = o.tx and tostring(o.tx) or nil, c = o.c or Color3.new(1, 1, 1), c2 = o.c2,
		n = o.n, r = o.r, dur = o.dur, mode = o.mode, size = o.size,
		pos = pos, from = o.from or pos, model = model, h = h or 4,
	})
end

function S.shake(pos, power)
	G.fx("quake", { pos = pos, r = 6 + (power or 1) * 6, power = power or 1 })
end

function S.flash(pos, color, radius)
	G.fx("nova", { pos = pos, r = radius or 8, c = color or Color3.new(1, 1, 1) })
end

local function realPlayer(u)
	local p = u and u.player
	if typeof(p) == "Instance" and p:IsA("Player") then
		return p
	end
	return nil
end
S.realPlayer = realPlayer

function S.title(u, text, color)
	local p = realPlayer(u)
	if p then
		G.Remotes.Fx:FireClient(p, "cine", { title = tostring(text), c = color })
	end
end

-- cutscene per chi ha creato l'idea (solo giocatori veri, non i bot).
-- Nel PvP dura al massimo CINE_MAX secondi e chi la guarda non prende danni intanto.
local CINE_MAX = 2.2
function S.cine(u, spec)
	local p = realPlayer(u)
	if not p then
		return false
	end
	if G.Config.Cinematics == false then
		S.title(u, spec.title or "", spec.c)
		return false
	end
	local ps = G.players[p]
	local now = G.now()
	if ps and ps.lastCine and now - ps.lastCine < CINE_GAP then
		S.title(u, spec.title or "", spec.c)
		return false
	end
	if ps then
		ps.lastCine = now
	end
	local total = 0
	local shots = {}
	for i, sh in ipairs(spec.shots or {}) do
		local t = math.clamp(sh.t or 1, 0.2, 1.5)
		if total + t > CINE_MAX then
			t = CINE_MAX - total
		end
		if t < 0.2 then
			break
		end
		total = total + t
		shots[i] = { from = sh.from, at = sh.at, to = sh.to, t = t, fov = sh.fov }
	end
	if total > 0 and not u.invulnerable then
		u.invulnerable = true
		u.cineGuard = true
		G.after(total, function()
			if u.cineGuard then
				u.cineGuard = nil
				u.invulnerable = nil
			end
		end, "cine")
	end
	G.Remotes.Fx:FireClient(p, "cine", { shots = shots, title = spec.title, c = spec.c, bars = spec.bars ~= false })
	return true
end

-- quanto i modificatori ("gigante", "di fuoco"...) cambiano il danno della voce: 0,5..2,5
function S.mul(item)
	local base = (item.entry and item.entry.d) or item.d or 10
	if base <= 0 then
		return 1
	end
	return math.clamp((item.d or base) / base, 0.5, 2.5)
end

-- avviso a terra prima di un colpo (regola PvP: almeno 0,5 s)
function S.warn(pos, r, time, color)
	G.fx("warn", { pos = pos, r = r, time = time or 0.5, c = color or Color3.fromRGB(255, 70, 50) })
end

-- l'unita' del giocatore che ha creato l'idea, e se l'idea e' ancora viva
function S.owner(rec)
	return rec and rec.ps and rec.ps.unit
end
function S.alive(rec)
	return rec and rec.alive
end

function S.base(u, item, aim, ps)
	local k = G.Kinds[item.kind]
	if k and k.use then
		return k.use(u, item, aim, ps)
	end
end

return Scena
