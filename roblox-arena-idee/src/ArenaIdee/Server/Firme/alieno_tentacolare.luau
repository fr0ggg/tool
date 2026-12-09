-- ALIENO TENTACOLARE (stella L, summon): il polpo alieno pasticcione afferra i nemici come sempre. Ogni
-- tanto saluta "CIAO TERRESTRE!" e fa la FIONDA: allunga un tentacolo lunghissimo a molla e la ventosa si
-- appiccica per terra sotto il nemico ("SCHLUP!", cerchio d'avviso). Tira, tira, si allunga... e poi si
-- lancia lui stesso come un elastico! Vola a pancia in giu' ("WHEEE!") e si spiaccica addosso al nemico:
-- "SPLAT!", pozza rosa appiccicosa. Si rialza tutto storto: "OPS, TROPPO FORTE!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PURPLE = Color3.fromRGB(150, 70, 200)
	local PINK = Color3.fromRGB(255, 110, 200)

	local function sling(me, t, rec)
		local model = me.model
		if rec.slingBusy or not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cP = item.colors[1] or PURPLE
		local cK = item.colors[2] or PINK
		local c = G.fxColor(item.fx, cK)
		rec.slingBusy = true
		S.hold(me, 2.6)
		local T = S.ground(G.pos(t))
		local O = me.pos
		me.facing = G.flatDir(O, T)
		local h = math.clamp(me.height or 4, 2, 8)
		S.say(model, "CIAO TERRESTRE!", cK, 0.8)
		S.warn(T, 4.5, 1.3, c)
		-- il tentacolo: una fila di palline e la ventosa in punta
		local beads = {}
		for i = 1, 7 do
			beads[i] = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1) * (1.2 - i * 0.08), color = (i % 2 == 0) and cK or cP, life = 2.4 })
		end
		local cup = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 1.8, 1.8), color = cK, life = 2.4 })
		local st = { reach = 0, wig = 1 }
		S.loop(function(dt, tt)
			if not (cup.Parent and me.alive) then
				return false
			end
			local A = me.pos + UP * (h * 0.4)
			local B = A:Lerp(T + UP * 0.3, st.reach)
			local side = Vector3.new(-me.facing.Z, 0, me.facing.X)
			for i = 1, #beads do
				local f = i / (#beads + 1)
				local p = A:Lerp(B, f) + side * math.sin(f * math.pi * 2 + tt * 10) * 0.6 * st.wig + UP * math.sin(f * math.pi) * 1.5
				if beads[i].Parent then
					beads[i].CFrame = CFrame.new(p)
				end
			end
			cup.CFrame = CFrame.new(B) * CFrame.Angles(0, 0, math.pi / 2)
			return true
		end, 2.4)
		S.anim(0.45, function(a)
			st.reach = S.ease.out(a)
		end, function()
			S.show("label", T + UP * 4, { tx = "SCHLUP!", c = cK, size = 1 })
		end)
		S.seq({
			{ 0.55, function()
				if me.alive then
					S.say(model, "TIRA... TIRA...", cP, 0.6)
					st.wig = 0.2
				end
			end },
			{ 1.0, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.say(model, "WHEEE!", cK, 0.5)
				local from = me.pos
				local stop = T - me.facing * 1.5
				S.anim(0.3, function(a)
					if me.alive then
						me.pos = S.ground(from:Lerp(stop, a))
						st.reach = 1
					end
				end, function()
					if not (me.alive and S.alive(rec)) then
						return
					end
					S.show("label", T + UP * 6, { tx = "SPLAT!", c = cK, size = 1.4 })
					S.fx("pop", { c = cK, pos = T + UP, r = 4.5 })
					S.show("props", T + UP, { mode = "ball", c = cK, n = 8, size = 0.5 })
					S.part({ shape = "Cylinder", size = Vector3.new(0.15, 7, 7), color = cK, transp = 0.3, life = 1.4, cf = CFrame.new(T + UP * 0.1) * CFrame.Angles(0, 0, math.pi / 2) })
					local _, list = S.hit(me, T, 4.5, 10 * k, { knock = 20, up = 10, fx = item.fx, bag = rec })
					for i = 1, #(list or {}) do
						S.status(list[i].u, "sticky", 2)
					end
					for i = 1, #beads do
						S.remove(beads[i])
					end
					S.remove(cup)
				end)
			end },
			{ 1.8, function()
				if me.alive and model.Parent then
					S.say(model, "OPS, TROPPO FORTE!", cP, 0.7)
				end
			end },
			{ 2.6, function()
				rec.slingBusy = nil
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = { every = 7, range = 28, pause = 2.4, next = G.now() + 0.6, fn = function(me, t)
				return sling(me, t, rec)
			end }
		end,
	}
end
