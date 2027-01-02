-- CERVO (stella F, evocazione): il cervo carica come sempre, ma ogni tanto si pianta e lancia il suo
-- BRAMITO ("BRAAAM!"): onde di suono escono dalla bocca e i palchi gli crescono enormi, ramo dopo ramo,
-- con le punte che si accendono. A terra si disegna la corsia fino al nemico (l'avviso). Poi parte a
-- testa bassa: chi infilza lo carica sui palchi e lo lancia all'indietro, oltre la sua schiena ("HOP!").
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BONE = Color3.fromRGB(235, 220, 190)
	local GOLD = Color3.fromRGB(255, 220, 120)

	-- i palchi (rami fatti di parti) seguono la testa del cervo: il modello quadrupede non ha il giunto Head
	local function antlers(me, c, life)
		local model = me.model
		local h = S.height(model)
		local L = math.max(2.2, h * 0.5)
		local spec = {
			-- { lato, offset dal centro testa, inclinazione, lunghezza relativa }
			{ 1, Vector3.new(0.5, 0, 0), 0.5, 1 }, { 1, Vector3.new(0.9, 0.6, 0.2), 1.0, 0.5 }, { 1, Vector3.new(0.6, 0.9, -0.3), 0.2, 0.55 },
			{ -1, Vector3.new(-0.5, 0, 0), -0.5, 1 }, { -1, Vector3.new(-0.9, 0.6, 0.2), -1.0, 0.5 }, { -1, Vector3.new(-0.6, 0.9, -0.3), -0.2, 0.55 },
		}
		local parts = {}
		for i = 1, #spec do
			parts[i] = S.part({ size = Vector3.new(0.3, 0.1, 0.3), color = i % 3 == 1 and BONE or c, neon = i % 3 ~= 1, life = life })
		end
		local grow = 0
		S.anim(0.6, function(a)
			grow = S.ease.back(a)
		end)
		S.loop(function(dt, t)
			if t > life or not (me.alive and model.Parent) then
				for i = 1, #parts do
					S.remove(parts[i])
				end
				return false
			end
			local head = S.cf(model) * CFrame.new(0, h * 0.75, -h * 0.45)
			for i = 1, #spec do
				local s = spec[i]
				local len = L * s[4] * math.max(0.05, grow)
				if parts[i].Parent then
					parts[i].Size = Vector3.new(0.3, len, 0.3)
					parts[i].CFrame = head * CFrame.new(s[2] * L * 0.5) * CFrame.Angles(0, 0, -s[3]) * CFrame.new(0, len / 2, 0)
				end
			end
			return true
		end, life + 0.2)
	end

	local function bellow(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[2] or GOLD)
		S.hold(me, 2.4)
		local from = me.pos
		local d = G.flatDir(from, G.pos(t))
		me.facing = d
		S.say(model, "BRAAAM!", c, 1)
		antlers(me, c, 2.6)
		for i = 0, 2 do
			G.after(i * 0.2, function()
				if me.alive then
					S.show("ring", me.pos + d * (2 + i * 2) + UP * 3, { c = c, r = 2 + i * 1.5 })
				end
			end, "cervo")
		end
		-- la corsia d'avviso: dal cervo a un po' oltre il nemico (bloccata adesso)
		local gap = Vector3.new(G.pos(t).X - from.X, 0, G.pos(t).Z - from.Z).Magnitude
		local len = math.clamp(gap + 4, 8, 28)
		local to = S.ground(from + d * len)
		local lane = S.part({ size = Vector3.new(3.4, 0.08, len), cf = S.face(S.ground(from + d * (len / 2)) + UP * 0.1, d), color = c, neon = true, transp = 0.55, life = 1.6 })
		S.warn(to, 3.5, 0.9, c)
		S.seq({
			{ 0.4, function()
				if me.alive and model.Parent then
					S.pose(model, "LegFL", CFrame.Angles(math.rad(-30), 0, 0), 0.1)
					S.fx("thud", { pos = me.pos, r = 2 })
				end
			end },
			{ 0.95, function()
				S.fade(lane, 0.4)
				if not (me.alive and model.Parent and S.alive(rec)) then
					return
				end
				S.pose(model, "LegFL", CFrame.new(), 0.1)
				local seen = {}
				local last = from
				S.fx("dash", { model = model, c = c })
				S.anim(0.4, function(a)
					if not me.alive then
						return
					end
					local p = S.ground(from:Lerp(to, S.ease.inOut(a)))
					me.pos = p
					me.facing = d
					local hits = S.sweep(me, last, p, 3, 11 * k, { knock = 0, fx = item.fx, bag = rec }, seen)
					for i = 1, #hits do
						local o = hits[i]
						G.knock(o, -d * 55 + UP * 75)
						S.show("label", G.pos(o) + UP * 4, { tx = "HOP!", c = c })
						S.show("glyphs", o, { tx = "*", c = BONE, n = 4, mode = "burst" })
					end
					last = p
				end, function()
					if me.alive then
						S.fx("blast", { pos = me.pos, r = 3, c = c })
						S.shake(me.pos, 1)
					end
				end)
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 26,
				pause = 2.4,
				fn = function(me, t)
					return bellow(me, t, rec)
				end,
			}
		end,
	}
end
