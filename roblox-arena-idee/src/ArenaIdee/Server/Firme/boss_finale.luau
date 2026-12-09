-- BOSS FINALE (stella C): il boss entra a passi pesanti (la terra trema a ogni "BUM!") e sopra la sua
-- testa girano tre gemme viola: sono le sue tre FASI. Ogni mossa speciale spacca una gemma e annuncia la
-- fase ("FASE 1!"...), come nei combattimenti di fine livello:
--  1 PUGNO A TERRA: alza il pugno, anello d'avviso attorno a lui, poi l'onda d'urto.
--  2 PIOGGIA DI FIAMME: quattro cerchi attorno al nemico, dal cielo cadono palle di fuoco.
--  3 CARICA FINALE: la corsia si accende, il boss parte a testa bassa e travolge tutto.
-- Dopo la terza le gemme si riaccendono ("ANCORA!") e si ricomincia.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GEM = Color3.fromRGB(190, 80, 255)
	local FIRE = Color3.fromRGB(255, 110, 30)

	local function phaseLabel(me, n, txt)
		S.show("label", me.model, { tx = "FASE " .. n .. "!", c = GEM })
		S.say(me.model, txt, GEM, 1)
	end

	local function special(me, t, rec)
		if not (me.model and me.model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local size = math.clamp(item.size or 1, 0.6, 2.5)
		local ph = me.bossPhase or 1
		me.bossPhase = ph % 3 + 1
		local gems = me.bossGems
		if gems and gems[ph] and gems[ph].Parent then
			S.show("sparkle", gems[ph], { c = GEM, n = 10 })
			S.remove(gems[ph])
		end
		if ph == 1 then
			-- pugno a terra
			S.hold(me, 1.4)
			phaseLabel(me, 1, "PUGNO A TERRA!")
			S.pose(me.model, "ArmR", CFrame.Angles(math.rad(170), 0, 0), 0.4)
			local R = 9 * size
			S.warn(me.pos, R, 0.8, GEM)
			S.seq({ { 0.8, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.pose(me.model, "ArmR", CFrame.Angles(math.rad(-30), 0, 0), 0.1)
				S.hit(me, me.pos, R, 8 * k, { knock = 60, fx = item.fx, bag = rec })
				S.fx("quake", { pos = me.pos, r = R, big = true })
				S.show("ring", me.pos, { c = GEM, r = R })
				G.after(0.5, function()
					if me.model and me.model.Parent then
						S.pose(me.model, "ArmR", CFrame.new(), 0.3)
					end
				end, "boss braccio")
			end } })
		elseif ph == 2 then
			-- pioggia di fiamme
			S.hold(me, 1.6)
			phaseLabel(me, 2, "PIOGGIA DI FIAMME!")
			S.pose(me.model, "ArmL", CFrame.Angles(math.rad(160), 0, 0), 0.3)
			S.pose(me.model, "ArmR", CFrame.Angles(math.rad(160), 0, 0), 0.3)
			local tp = S.ground(G.pos(t))
			for i = 1, 4 do
				local off = i == 1 and Vector3.new() or Vector3.new(math.cos(i * 2.1), 0, math.sin(i * 2.1)) * 5
				local p = S.ground(tp + off)
				local delay = 0.7 + i * 0.15
				S.warn(p, 3.5, delay, FIRE)
				S.seq({ { delay - 0.3, function()
					if not (me.alive and S.alive(rec)) then
						return
					end
					local fb = S.part({ shape = "Ball", size = Vector3.new(2, 2, 2), color = FIRE, neon = true, life = 1 })
					S.fly(fb, p + UP * 25, p + UP * 0.5, 0.3, 0, function()
						S.remove(fb)
						if me.alive then
							S.hit(me, p, 3.5, 6 * k, { burn = 2, fx = item.fx, bag = rec })
							S.fx("boom", { pos = p, r = 3.5, c = FIRE })
						end
					end)
				end } })
			end
			G.after(1.4, function()
				if me.model and me.model.Parent then
					S.pose(me.model, "ArmL", CFrame.new(), 0.3)
					S.pose(me.model, "ArmR", CFrame.new(), 0.3)
				end
			end, "boss braccia")
		else
			-- carica finale
			S.hold(me, 1.8)
			phaseLabel(me, 3, "CARICA FINALE!")
			local from = me.pos
			local d = G.flatDir(from, G.pos(t))
			local len = math.min(26, (G.pos(t) - from).Magnitude + 6)
			local to = S.ground(from + d * len)
			me.facing = d
			for i = 1, 3 do
				S.warn(S.ground(from + d * (len * i / 3)), 3 * size + 1, 0.8, GEM)
			end
			S.pose(me.model, "Head", CFrame.Angles(math.rad(-25), 0, 0), 0.3)
			S.seq({ { 0.8, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.fx("dash", { model = me.model, c = GEM })
				local seen = {}
				local prev = from
				S.anim(0.4, function(a)
					if not me.alive then
						return
					end
					local p = S.ground(from:Lerp(to, a))
					me.pos = p
					S.sweep(me, prev + UP, p + UP, 2.5 * size, 10 * k, { knock = 90, stun = 0.6, fx = item.fx, bag = rec }, seen)
					prev = p
				end, function()
					if me.model and me.model.Parent then
						S.pose(me.model, "Head", CFrame.new(), 0.3)
						S.shake(me.pos, 1.5)
						S.show("label", me.model, { tx = "ANCORA!", c = GEM })
					end
					-- le gemme si riaccendono
					local gs = me.bossGems
					if gs then
						for i = 1, 3 do
							if not (gs[i] and gs[i].Parent) then
								gs[i] = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1) * size, color = GEM, neon = true, life = 30 })
							end
						end
					end
				end)
			end } })
		end
		return true
	end

	return {
		onUnit = function(u, rec)
			u.bossPhase = 1
			u.special = {
				every = 4.5,
				range = 30,
				pause = 1.6,
				fn = function(me, t)
					return special(me, t, rec)
				end,
			}
		end,
		onSpawn = function(rec)
			local item = rec.item
			local size = math.clamp(item.size or 1, 0.6, 2.5)
			local owner = S.owner(rec)
			if owner then
				S.title(owner, "BOSS FINALE", GEM)
			end
			for _, u in ipairs(rec.units) do
				S.hold(u, 1.6)
				u.bossGems = {}
				for i = 1, 3 do
					u.bossGems[i] = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1) * size, color = GEM, neon = true, life = 30 })
				end
				-- passi pesanti (solo scossa, nessun danno)
				for i = 1, 3 do
					G.after(i * 0.45, function()
						if u.alive and u.model and u.model.Parent then
							S.shake(u.pos, 1)
							S.say(u.pos + UP * 2, "BUM!", GEM, 0.4)
						end
					end, "boss passi")
				end
			end
			-- un solo ciclo per tutte le gemme
			S.loop(function(dt, t)
				if not S.alive(rec) then
					return false
				end
				for _, u in ipairs(rec.units) do
					local gs = u.bossGems
					if gs then
						local top = u.pos + UP * ((u.height or 8) + 2)
						for i = 1, 3 do
							local g = gs[i]
							if g and g.Parent then
								if not u.alive then
									S.remove(g)
								else
									local a = t * 2 + i * 2.09
									g.CFrame = CFrame.new(top + Vector3.new(math.cos(a) * 2.2 * size, math.sin(t * 3 + i) * 0.3, math.sin(a) * 2.2 * size))
								end
							end
						end
					end
				end
				return true
			end, 30)
		end,
		onEnd = function(rec)
			for _, u in ipairs(rec.units or {}) do
				if u.bossGems then
					for i = 1, 3 do
						S.remove(u.bossGems[i])
					end
				end
			end
		end,
	}
end
