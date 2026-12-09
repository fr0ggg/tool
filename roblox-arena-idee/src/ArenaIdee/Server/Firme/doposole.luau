-- DOPOSOLE (stella T, buff): fresco fresco, via scottature, veleni e brutti stati, come sempre. In piu' il
-- flacone verde ti galleggia accanto, prende la mira e "SPLORT!": un goccione di gel all'aloe vola ad arco e
-- cade ai piedi del nemico, allargandosi in una pozza fresca e lucida (il cerchio e' l'avviso). Lui ci
-- scivola sopra: "AAAH... FRESCHINO!". Poi dalla pozza spunta una PIANTA DI ALOE che apre le foglie come un
-- ventaglio e, "FLAP!", gli fa una ventata cosi' fresca che lo spedisce lontano.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ALOE = Color3.fromRGB(150, 225, 140)
	local LEAF = Color3.fromRGB(70, 160, 90)
	local WHITE = Color3.fromRGB(245, 255, 250)
	local ICE = Color3.fromRGB(190, 240, 255)
	local ROT = CFrame.Angles(0, 0, math.pi / 2)
	local NL = 5

	local function soothe(ps, item)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cA = item.colors[1] or ALOE
		local cW = item.colors[2] or WHITE
		local c = G.fxColor(item.fx, cA)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.2
		local bottle = S.prop("bottle", "bottle", { cA, cW }, 2)
		S.remove(bottle, L)
		local puddle = S.part({ shape = "Cylinder", size = Vector3.new(0.15, 0.1, 0.1), color = cA, transp = 0.25, mat = "Glass", life = L })
		local leaves = {}
		for i = 1, NL do
			leaves[i] = S.part({ shape = "Wedge", size = Vector3.new(0.5, 0.1, 1.2), color = LEAF, life = L })
		end
		-- sq = spremuta (inclinazione del flacone), pd = raggio pozza, gr = crescita aloe, fan = apertura, flap = colpo
		local st = { sq = 0, pd = 0, gr = 0, fan = 0, flap = 0, on = true }
		S.loop(function(dt, t)
			if not (st.on and puddle.Parent and bottle.Parent) then
				return false
			end
			local me = u.alive and G.pos(u) or P
			local B = me + side * 2.2 + UP * (1.5 + math.sin(t * 4) * 0.25)
			S.place(bottle, CFrame.lookAt(B, B + d) * CFrame.Angles(-1.2 * st.sq, 0, 0) * CFrame.new(0, -1, 0))
			if st.pd > 0 then
				puddle.Size = Vector3.new(0.15, st.pd * 2, st.pd * 2)
				puddle.CFrame = CFrame.new(P + UP * 0.08) * ROT
			end
			for i = 1, NL do
				local spread = (i - (NL + 1) / 2) * (0.25 + 0.3 * st.fan)
				local h = 0.2 + 5 * st.gr
				local lean = 0.35 * st.fan - 1.5 * st.flap
				local cf = CFrame.lookAt(P, P + d) * CFrame.Angles(0, spread, 0) * CFrame.Angles(lean + 0.05 * math.sin(t * 5 + i), 0, 0)
				leaves[i].Size = Vector3.new(0.5, h, 1.2)
				leaves[i].CFrame = cf * CFrame.new(0, h / 2, 0)
			end
			return true
		end, L)
		S.say(bottle, "MIRA... SPLORT!", cA, 0.6)
		S.anim(0.25, function(a)
			st.sq = a
		end)
		S.warn(P, 4, 0.85, c)
		local glob = S.part({ shape = "Ball", size = Vector3.new(1.6, 1.3, 1.6), color = cA, transp = 0.2, mat = "Glass", life = 1.2 })
		S.fly(glob, (u.alive and G.pos(u) or P) + side * 2.2 + UP * 2.5, P + UP * 0.6, 0.55, 6, function()
			S.fade(glob, 0.15)
			S.show("label", P + UP * 4, { tx = "SPLORT!", c = cA, size = 1 })
			S.anim(0.25, function(a)
				st.pd = 4.5 * S.ease.out(a)
			end)
			S.anim(0.2, function(a)
				st.sq = 1 - a
			end)
		end)
		S.seq({
			{ 1.0, function()
				if not u.alive then
					return
				end
				S.say(P + UP * 6, "AAAH... FRESCHINO!", ICE, 0.8)
				S.show("glyphs", P + UP * 2, { tx = "*", c = ICE, n = 8, mode = "burst", r = 3 })
				S.hit(u, P, 4.5, 4 * k, { knock = 8, stun = 0.6, slow = 1.5, fx = item.fx, bag = bag })
			end },
			{ 1.2, function()
				S.anim(0.4, function(a)
					st.gr = S.ease.back(a)
				end)
				S.warn(P, 5, 0.85, c)
			end },
			{ 1.6, function()
				S.say(P + UP * 7, "ALOE IN ARRIVO...", LEAF, 0.6)
				S.anim(0.3, function(a)
					st.fan = S.ease.out(a)
				end)
			end },
			{ 1.95, function()
				S.anim(0.15, function(a)
					st.flap = a
				end)
			end },
			{ 2.05, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "FLAP!", c = LEAF, size = 1.3 })
				S.show("ring", P + UP * 1.5, { c = ICE, r = 6 })
				S.fx("cone", { c = ICE, dir = d, from = P, range = 10 })
				S.hit(u, P - d * 2, 5.5, 8 * k, { knock = 40, up = 10, fx = item.fx, bag = bag })
			end },
			{ 2.6, function()
				st.on = false
				S.fade(puddle, 0.4)
				S.fade(bottle, 0.3)
				for i = 1, NL do
					S.fade(leaves[i], 0.3)
				end
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.15, function()
				soothe(ps, item)
			end, "doposole")
		end,
	}
end
