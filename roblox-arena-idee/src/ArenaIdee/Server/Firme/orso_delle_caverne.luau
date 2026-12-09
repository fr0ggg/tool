-- ORSO DELLE CAVERNE (stella R, summon): l'orsone dell'era glaciale abbraccia e stritola come sempre. Ogni
-- tanto pero' gli viene un gran prurito: "AH... CHE PRURITO!". Dietro di lui spunta un ABETE carico di neve e
-- l'orso ci si gratta la schiena, su e giu', e l'albero si piega sempre di piu' all'indietro, "CRIC...
-- CRAC...". Poi l'orso si sposta di colpo, "OPS!": l'abete scatta in avanti come una molla ("SBRANG!") e
-- lancia tutta la sua neve sul nemico (il cerchio e' l'avviso): "PLOFF!". L'orso si stiracchia: "AAAH, MEGLIO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BARK = Color3.fromRGB(110, 75, 45)
	local PINE = Color3.fromRGB(40, 100, 60)
	local SNOW = Color3.fromRGB(245, 250, 255)
	local VERT = CFrame.Angles(0, 0, math.pi / 2)

	local function scratch(me, t, rec)
		if rec.itchBusy or not (me.model and me.model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		rec.itchBusy = true
		local item = rec.item
		local k = S.mul(item)
		local cB = item.colors[1] or Color3.fromRGB(120, 80, 50)
		local c = G.fxColor(item.fx, Color3.fromRGB(150, 210, 255))
		S.hold(me, 2.6)
		local A = S.ground(G.pos(me))
		local P = S.ground(G.pos(t))
		local d = G.flatDir(A, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local T = S.ground(A - d * 3)
		local L = 2.8
		local trunk = S.part({ shape = "Cylinder", size = Vector3.new(4, 1, 1), color = BARK, mat = "Wood", life = L })
		local tiers, caps = {}, {}
		for i = 1, 3 do
			tiers[i] = S.part({ shape = "Cylinder", size = Vector3.new(2, 6 - i * 1.4, 6 - i * 1.4), color = PINE, mat = "Grass", life = L })
			caps[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 5.4 - i * 1.4, 5.4 - i * 1.4), color = SNOW, mat = "Snow", life = L })
		end
		local load = S.part({ shape = "Ball", size = Vector3.new(3.4, 3.4, 3.4), color = SNOW, mat = "Snow", life = L })
		-- ang > 0 = piegato all'indietro (lontano dal nemico), ang < 0 = in avanti
		local st = { ang = 0, rise = 0, held = true }
		S.loop(function()
			if not trunk.Parent then
				return false
			end
			local base = CFrame.new(T - UP * (9 * (1 - st.rise))) * CFrame.fromAxisAngle(side, st.ang)
			trunk.CFrame = base * CFrame.new(0, 2, 0) * VERT
			for i = 1, 3 do
				tiers[i].CFrame = base * CFrame.new(0, 2.6 + i * 1.6, 0) * VERT
				caps[i].CFrame = base * CFrame.new(0, 3.7 + i * 1.6, 0) * VERT
			end
			if st.held then
				load.CFrame = base * CFrame.new(0, 9.6, 0)
			end
			return S.alive(rec)
		end, L)
		S.say(me.model, "AH... CHE PRURITO!", cB, 0.8)
		S.fx("uproot", { pos = T, r = 3 })
		S.anim(0.4, function(a)
			st.rise = S.ease.back(a)
		end)
		S.warn(P, 4, 1.55, c)
		S.seq({
			{ 0.4, function()
				S.anim(1.0, function(a)
					st.ang = 0.55 * a + math.sin(a * math.pi * 6) * 0.05
					if me.alive then
						me.pos = S.ground(A - d * 0.4 * a + side * math.sin(a * math.pi * 6) * 0.5)
					end
				end)
			end },
			{ 0.9, function()
				S.say(T + UP * 11, "CRIC... CRAC...", SNOW, 0.5)
			end },
			{ 1.4, function()
				if not S.alive(rec) then
					return
				end
				if me.model and me.model.Parent then
					S.say(me.model, "OPS!", cB, 0.5)
				end
				local p0 = me.pos
				S.anim(0.2, function(a)
					if me.alive then
						me.pos = S.ground(p0 + side * 3 * a)
					end
				end)
				S.anim(0.6, function(a)
					st.ang = 0.55 - 0.9 * S.ease.elastic(a)
				end)
				S.show("label", T + UP * 10, { tx = "SBRANG!", c = PINE, size = 1.1 })
				G.after(0.12, function()
					if not load.Parent then
						return
					end
					st.held = false
					S.fly(load, load.Position, P + UP * 1.2, 0.4, 5, function()
						if not (S.alive(rec) and me.alive) then
							return
						end
						S.show("label", P + UP * 5, { tx = "PLOFF!", c = SNOW, size = 1.4 })
						S.show("smoke", P, { c = SNOW, n = 8, r = 3 })
						S.fx("thud", { pos = P, r = 4 })
						local _, list = S.hit(me, P, 4, 10 * k, { knock = 8, stun = 0.6, fx = item.fx, bag = rec })
						for i = 1, #(list or {}) do
							S.status(list[i].u, "slow", 1.5)
						end
						S.anim(0.3, function(a)
							load.Size = Vector3.new(3.4 + a * 3, 3.4 - a * 2, 3.4 + a * 3)
							load.CFrame = CFrame.new(P + UP * (1.2 - a * 0.8))
						end)
					end)
				end, "orso_delle_caverne")
			end },
			{ 2.2, function()
				if me.model and me.model.Parent then
					S.say(me.model, "AAAH, MEGLIO!", cB, 0.5)
				end
				S.fade(load, 0.4)
				S.fade(trunk, 0.4)
				for i = 1, 3 do
					S.fade(tiers[i], 0.4)
					S.fade(caps[i], 0.4)
				end
			end },
			{ 2.6, function()
				rec.itchBusy = nil
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 30,
				pause = 2.6,
				next = G.now() + 0.6,
				fn = function(me, t)
					return scratch(me, t, rec)
				end,
			}
		end,
	}
end
