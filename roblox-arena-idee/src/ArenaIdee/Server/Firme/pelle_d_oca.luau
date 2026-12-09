-- PELLE D'OCA (stella O, aura): il brivido che congela chi ti sta appiccicato resta. In piu' il brivido
-- passa al pavimento sotto il nemico: "BRRR..." e la terra fa la PELLE D'OCA, tanti puntini bianchi che
-- spuntano tutti insieme (il cerchio e' l'avviso). "BRIVIDO!": il pavimento trema e al nemico battono i
-- denti, "TA-TA-TA!". Poi i puntini diventano ghiaccioli a punta e "BRIVIDONE!" scoppiano in fiocchi di neve.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ICE = Color3.fromRGB(170, 225, 255)
	local WHITE = Color3.fromRGB(250, 252, 255)
	local N = 14

	local function shiver(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cI = item.colors[1] or ICE
		local cW = item.colors[2] or WHITE
		local c = G.fxColor(item.fx, cI)
		local P = S.ground(G.pos(e))
		local L = 3.2
		local bumps = {}
		for i = 1, N do
			local ring = (i <= 6) and 1.8 or 3.6
			local a = i * 2.4
			bumps[i] = {
				off = Vector3.new(math.cos(a), 0, math.sin(a)) * (ring + (i % 3) * 0.4),
				p = S.part({ shape = "Ball", size = Vector3.new(0.2, 0.2, 0.2), color = cW, mat = "Ice", life = L }),
			}
		end
		-- grow = puntini (0..1), spike = ghiaccioli (0..1), jit = tremolio
		local st = { grow = 0, spike = 0, jit = 0 }
		S.loop(function(dt, t)
			if not bumps[1].p.Parent then
				return false
			end
			for i = 1, N do
				local b = bumps[i]
				local w = 0.9 * st.grow * (1 - st.spike * 0.4)
				local h = 0.7 * st.grow + 2.2 * st.spike
				local j = Vector3.new(math.sin(t * 50 + i) * st.jit, 0, math.cos(t * 47 + i) * st.jit)
				b.p.Size = Vector3.new(math.max(0.2, w), math.max(0.2, h), math.max(0.2, w))
				b.p.CFrame = CFrame.new(P + b.off + j + UP * (h * 0.3))
			end
			return u.alive
		end, L)
		S.say(P + UP * 7, "BRRR...", cI, 0.9)
		S.show("smoke", P + UP * 2, { c = cI, n = 5 })
		S.warn(P, 4.5, 0.9, c)
		S.anim(0.6, function(a)
			st.grow = S.ease.back(a)
		end)
		G.after(0.9, function()
			if not u.alive then
				return
			end
			st.jit = 0.25
			S.show("label", P + UP * 6, { tx = "BRIVIDO!", c = cI, size = 1.1 })
			local _, list = S.hit(u, P, 4.5, 4 * k, { knock = 0, slow = 2, fx = item.fx, bag = bag })
			for i = 1, #list do
				S.show("label", G.pos(list[i].u) + UP * 4, { tx = "TA-TA-TA!", c = cW, size = 0.8 })
			end
			S.warn(P, 5, 1, c)
			S.anim(0.8, function(a)
				st.spike = S.ease.inOut(a)
			end)
		end, "pelle brivido")
		G.after(1.9, function()
			st.jit = 0
			if not u.alive then
				return
			end
			S.show("label", P + UP * 7, { tx = "BRIVIDONE!", c = c, size = 1.4 })
			S.show("glyphs", P + UP * 3, { tx = "*", c = cW, mode = "burst", n = 10 })
			S.fx("spikes", { c = cI, pos = P, r = 4 })
			S.hit(u, P, 5, 7 * k, { knock = 22, up = 10, freeze = 0.7, fx = item.fx, bag = bag })
			for i = 1, N do
				S.fade(bumps[i].p, 0.3)
			end
		end, "pelle brividone")
		G.after(2.3, function()
			if u.alive then
				S.say(u.model, "CHE FREDDO!", cI, 0.8)
			end
		end, "pelle freddo")
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.2, function()
				shiver(ps, item)
			end, "pelle_d_oca")
		end,
	}
end
