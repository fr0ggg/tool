-- SPALLIERA (stella K, buff): l'allenamento che fa saltare altissimo resta. In piu' alle spalle del nemico
-- spunta da terra una spalliera di legno: "ALLA SPALLIERA!", e lui ci resta appeso come a lezione. Poi i
-- pioli si piegano all'indietro come un arco, "GNIIIC..." (il cerchio avvisa), e scattano in avanti come
-- una fionda gigante: "TWANG!", e il nemico viene rispedito lontano, verso di te.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(215, 175, 115)
	local DARK = Color3.fromRGB(150, 105, 60)
	local GREEN = Color3.fromRGB(110, 220, 120)

	local function spalliera(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cW = item.colors[1] or WOOD
		local cD = item.colors[2] or DARK
		local c = G.fxColor(item.fx, GREEN)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local Bp = P + d * 2.2
		local hinge = S.face(Bp, d)
		local L = 3
		local bits = {}
		for sx = -1, 1, 2 do
			bits[#bits + 1] = { p = S.part({ size = Vector3.new(0.45, 7, 0.45), color = cD, mat = "Wood", life = L }), off = CFrame.new(sx * 2.1, 3.5, 0) }
		end
		for i = 1, 6 do
			bits[#bits + 1] = { p = S.part({ shape = "Cylinder", size = Vector3.new(4.2, 0.35, 0.35), color = cW, mat = "Wood", life = L }), off = CFrame.new(0, i * 1.05, 0) }
		end
		local st = { ang = 0, rise = -7.2 }
		S.loop(function(dt, t)
			if not bits[1].p.Parent then
				return false
			end
			local base = hinge * CFrame.new(0, st.rise, 0) * CFrame.Angles(st.ang, 0, 0)
			for i = 1, #bits do
				local b = bits[i]
				local bend = 0
				if i > 2 then
					bend = st.ang * 0.35 * (i - 2) / 6
				end
				b.p.CFrame = base * CFrame.new(0, 0, bend * 2) * b.off
			end
			return true
		end, L)
		S.anim(0.35, function(a)
			st.rise = -7.2 * (1 - S.ease.back(a))
		end)
		S.fx("uproot", { pos = Bp, r = 3 })
		S.say(u.model, "ALLA SPALLIERA!", c, 0.8)
		S.warn(P, 3, 0.75, c)
		S.seq({
			{ 0.75, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "APPESO!", c = cW, size = 0.9 })
				S.hit(u, P, 3, 3 * k, { knock = 0, stun = 1.2, fx = item.fx, bag = bag })
			end },
			{ 0.85, function()
				S.say(bits[3].p, "GNIIIC...", cD, 0.7)
				S.warn(Bp, 4.5, 0.75, c)
				S.anim(0.6, function(a)
					st.ang = -0.5 * S.ease.out(a)
				end)
			end },
			{ 1.6, function()
				S.anim(0.45, function(a)
					st.ang = -0.5 + 0.5 * S.ease.elastic(a)
				end)
				if not u.alive then
					return
				end
				S.show("label", P + UP * 7, { tx = "TWANG!", c = c, size = 1.4 })
				S.show("ring", Bp + UP * 2, { c = c, n = 3 })
				S.shake(Bp, 1)
				S.hit(u, Bp, 4.5, 9 * k, { knock = 32, up = 14, fx = item.fx, bag = bag })
			end },
			{ 2.4, function()
				for i = 1, #bits do
					S.fade(bits[i].p, 0.4)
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
				spalliera(ps, item)
			end, "spalliera")
		end,
	}
end
