-- PAGURO (stella I, summon): il paguro fa da muro come sempre, ma ogni tanto si lamenta "CASA STRETTA!":
-- sguscia fuori dalla sua conchiglietta e le tira un calcio verso il nemico (la riga a terra e' l'avviso),
-- "TOC!". Intanto sopra il nemico compare una conchiglia enorme che gira piano: e' la casa nuova! Cade
-- giu' "BUM!" e lo schiaccia (cerchio d'avviso), il paguro ci corre dentro tutto contento: "PERFETTA!".
-- La prima volta trasloca davvero: diventa piu' grosso e si cura un po'.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SHELL = Color3.fromRGB(235, 205, 165)
	local PINK = Color3.fromRGB(255, 160, 150)
	local RED = Color3.fromRGB(220, 70, 50)

	local function move(me, t, rec)
		local model = me.model
		if me.trasloco or not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, RED)
		local cShell = item.colors[2] or SHELL
		me.trasloco = true
		S.hold(me, 3.3)
		local P = S.ground(G.pos(t))
		local O = S.ground(me.pos)
		local d = G.flatDir(O, P)
		if d.Magnitude < 0.1 then
			d = me.facing or Vector3.new(0, 0, -1)
		end
		me.facing = d
		local h = S.height(model)
		local small = S.part({ shape = "Ball", size = Vector3.new(1.6, 1.6, 1.6), color = cShell, mat = "Pebble", life = 2, cf = CFrame.new(O + UP * (h + 0.6)) })
		S.say(model, "CASA STRETTA!", c, 0.8)
		S.show("tint", model, { c = PINK, dur = 0.6 })
		local big = S.prop("gem", "conch", { cShell, PINK }, 5)
		S.remove(big, 3.4)
		S.place(big, CFrame.new(P + UP * 60))
		S.seq({
			-- sguscia fuori e calcia la vecchia conchiglia
			{ 0.4, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.fx("line", { c = c, from = O + UP * 0.2, to = P + UP * 0.2, w = 0.8 })
				S.warn(P, 2.5, 0.6, c)
				S.show("label", O + UP * (h + 2), { tx = "PLOP!", c = PINK, size = 0.7 })
				S.fly(small, small.Position, O + d * 1.5 + UP * 0.8, 0.3, 2)
			end },
			{ 1.0, function()
				if not (me.alive and small.Parent) then
					return
				end
				local a0 = O + d * 1.5 + UP * 0.8
				local b0 = P + UP * 0.8
				local seen, last = {}, a0
				S.anim(0.25, function(a)
					local p = a0:Lerp(b0, a)
					small.CFrame = CFrame.new(p) * CFrame.Angles(a * 12, 0, 0)
					S.sweep(me, last, p, 1.5, 5 * k, { knock = 20, fx = item.fx, bag = rec }, seen)
					last = p
				end, function()
					S.show("label", P + UP * 4, { tx = "TOC!", c = cShell, size = 0.8 })
					S.fade(small, 0.3)
				end)
			end },
			-- la casa nuova scende sopra il nemico
			{ 0.9, function()
				if not (me.alive and big.Parent) then
					return
				end
				S.place(big, CFrame.new(P + UP * 16))
				S.fx("spawn", { c = cShell, pos = P + UP * 16, r = 3 })
				S.show("label", P + UP * 20, { tx = "CASA NUOVA!", c = cShell, size = 1 })
				S.warn(P, 4, 1.05, c)
				S.anim(0.8, function(a)
					if big.Parent then
						S.place(big, CFrame.new(P + UP * (16 + math.sin(a * 6) * 0.5)) * CFrame.Angles(0, a * 3, 0))
					end
				end)
			end },
			{ 1.75, function()
				if not big.Parent then
					return
				end
				S.anim(0.2, function(a)
					if big.Parent then
						S.place(big, CFrame.new(P + UP * (16 * (1 - a * a))) * CFrame.Angles(0, 3, 0))
					end
				end, function()
					if not (me.alive and S.alive(rec)) then
						return
					end
					S.show("label", P + UP * 7, { tx = "BUM!", c = c, size = 1.3 })
					S.fx("quake", { pos = P, r = 4 })
					S.hit(me, P, 4, 9 * k, { knock = 18, stun = 0.8, fx = item.fx, bag = rec })
				end)
			end },
			-- ci corre dentro
			{ 2.2, function()
				if not (me.alive and model.Parent) then
					return
				end
				local from = me.pos
				local to = P - d * 2
				S.anim(0.5, function(a)
					if me.alive then
						me.pos = S.ground(from:Lerp(to, a))
					end
				end, function()
					if not (me.alive and model.Parent) then
						return
					end
					if big.Parent then
						S.fade(big, 0.4)
					end
					S.say(model, "PERFETTA!", cShell, 0.9)
					S.show("sparkle", G.pos(me), { c = cShell, n = 6 })
					if not rec.paguroCasa then
						rec.paguroCasa = true
						local okS, sc = pcall(function()
							return model:GetScale()
						end)
						sc = (okS and type(sc) == "number") and sc or 1
						S.grow(model, sc, sc * 1.25, 0.4)
						G.heal(me, 40, me)
					end
				end)
			end },
			{ 3.2, function()
				me.trasloco = nil
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 9,
				range = 28,
				pause = 3,
				next = G.now() + 0.5,
				fn = function(me, t)
					return move(me, t, rec)
				end,
			}
		end,
	}
end
