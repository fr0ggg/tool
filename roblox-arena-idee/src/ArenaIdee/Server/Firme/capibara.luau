-- CAPIBARA (stella C): sulla testa del capibara spunta un mandarino e lui chiude gli occhi beato
-- "...TUTTO TRANQUILLO...": un'onda di calma azzurra si allarga attorno (cerchio = avviso) e chi c'e'
-- dentro si appisola ("Zzz") e smette di attaccare; il suo creatore si rilassa e recupera un po' di vita.
-- Intanto dietro il nemico si apre una pozza termale fumante (cerchio sull'acqua). Il capibara ci
-- va con calma, senza fretta, e gli da' una SPINTARELLA: il nemico vola dritto nella pozza, "SPLASH!",
-- e resta li' a mollo rallentato ("AAAH... CALDA!"). Poi la pozza evapora.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CALMA = Color3.fromRGB(140, 220, 230)
	local ACQUA = Color3.fromRGB(80, 170, 220)
	local MANDARINO = Color3.fromRGB(255, 150, 30)

	local function zen(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, CALMA)
		S.hold(me, 3.8)
		local home = me.pos
		local tp = S.ground(G.pos(t))
		local fwd = G.flatDir(home, tp)
		me.facing = fwd
		local h = S.height(model)
		local R = math.clamp(9 * (item.size or 1), 7, 14)
		local poolR = 4
		local pool = S.ground(tp + fwd * 6)

		-- 1) il mandarino sulla testa (segue il modello) e l'onda di calma
		local fruit = S.lid(model, { size = Vector3.new(0.7, 0.7, 0.7), pos = Vector3.new(0, h * 1.05, -h * 0.55), color = MANDARINO })
		fruit.part.Shape = Enum.PartType.Ball
		local leaf = S.lid(model, { size = Vector3.new(0.35, 0.08, 0.2), pos = Vector3.new(0.15, h * 1.05 + 0.4, -h * 0.55), color = Color3.fromRGB(70, 160, 60) })
		S.say(model, "...TUTTO TRANQUILLO...", c, 1.2)
		S.warn(home, R, 0.9, c)
		S.show("ring", me, { c = c, r = R, n = 3, dur = 1 })

		S.seq({
			-- 2) chi e' nell'onda si appisola, il creatore si rilassa
			{ 0.9, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				local list = G.targets(me.team, home, R)
				for i = 1, #list do
					local o = list[i].u
					S.status(o, "sleep", 1.6, 1, me)
					S.show("glyphs", o, { tx = "Zzz", c = c, mode = "rise", n = 4, dur = 1.4 })
				end
				local owner = S.owner(rec)
				if owner and owner.alive and (G.pos(owner) - home).Magnitude <= R + 6 then
					G.heal(owner, 6, me)
				end
				-- la pozza termale dietro il nemico
				local water = S.part({ shape = "Cylinder", size = Vector3.new(0.3, poolR * 2, poolR * 2), cf = CFrame.new(pool + UP * 0.1) * CFrame.Angles(0, 0, math.rad(90)), color = ACQUA, transp = 0.25, life = 3.4 })
				local rim = S.part({ shape = "Cylinder", size = Vector3.new(0.2, poolR * 2 + 1, poolR * 2 + 1), cf = CFrame.new(pool + UP * 0.05) * CFrame.Angles(0, 0, math.rad(90)), color = Color3.fromRGB(150, 140, 130), mat = "Slate", life = 3.4 })
				S.show("smoke", pool, { c = Color3.new(1, 1, 1), n = 6, dur = 2.4 })
				S.warn(pool, poolR, 1.6, ACQUA)
				G.after(2.6, function()
					if water.Parent then
						S.fade(water, 0.6)
					end
					if rim.Parent then
						S.fade(rim, 0.6)
					end
				end, "pozza evapora")
			end },
			-- 3) ci va con calma, seguendo il nemico assopito
			{ 1.3, function()
				if not me.alive then
					return
				end
				S.anim(0.8, function(a, dt)
					if me.alive and t.alive then
						local goal = S.ground(G.pos(t) - G.flatDir(me.pos, G.pos(t)) * 2.5)
						local step = goal - me.pos
						local maxStep = 14 * (dt or 0.03)
						if step.Magnitude > maxStep then
							step = step.Unit * maxStep
						end
						me.pos = S.ground(me.pos + step)
						me.facing = G.flatDir(me.pos, G.pos(t))
					end
				end)
				S.pose(model, "LegFL", CFrame.Angles(math.rad(-25), 0, 0), 0.4)
				S.pose(model, "LegFR", CFrame.Angles(math.rad(25), 0, 0), 0.4)
			end },
			-- avviso della spinta: fumetto e cerchio dove si trova il nemico
			{ 1.6, function()
				if me.alive and t.alive then
					S.say(model, "PERMESSO...", c, 0.6)
					S.warn(S.ground(G.pos(t)), 3.5, 0.6, c)
				end
			end },
			-- 4) SPINTARELLA verso la pozza
			{ 2.2, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.pose(model, "LegFL", CFrame.Angles(math.rad(-50), 0, 0), 0.1)
				S.pose(model, "LegFR", CFrame.Angles(math.rad(-50), 0, 0), 0.1)
				S.say(model, "SPINTARELLA.", c, 0.8)
				local front = me.pos + (me.facing or fwd) * 2.5
				local n, list = S.hit(me, front, 3.5, 6 * k, { knock = 4, fx = item.fx, bag = rec })
				for i = 1, #list do
					local o = list[i].u
					local d = pool - G.pos(o)
					local flat = Vector3.new(d.X, 0, d.Z)
					G.knock(o, (flat.Magnitude > 0.5 and flat.Unit or fwd) * math.min(40, flat.Magnitude * 5 + 10) + UP * 22)
				end
			end },
			-- 5) SPLASH nella pozza
			{ 2.8, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.fx("geyser", { c = ACQUA, pos = pool, r = poolR })
				local n, list = S.hit(me, pool, poolR + 1, 4 * k, { knock = 0, slow = 2, bag = rec })
				if n > 0 then
					S.show("label", pool + UP * 4, { tx = "SPLASH!", c = ACQUA })
					S.say(G.pos(list[1].u) + UP * 3, "AAAH... CALDA!", MANDARINO, 1.2)
				end
				S.pose(model, "LegFL", CFrame.new(), 0.3)
				S.pose(model, "LegFR", CFrame.new(), 0.3)
			end },
			-- 6) via il mandarino
			{ 3.8, function()
				if fruit.part.Parent then
					fruit.part:Destroy()
				end
				if leaf.part.Parent then
					leaf.part:Destroy()
				end
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 8,
				range = 18,
				pause = 3.6,
				fn = function(me, t)
					return zen(me, t, rec)
				end,
			}
		end,
	}
end
