-- BORCHIE (stella L, aura): le borchie che pungono chi ti si strofina addosso restano. In piu' dieci
-- borchie d'argento ti saltano via dalla giacca ("BORCHIE, VIA!") e si mettono in cerchio attorno al
-- nemico: in mezzo compare una CINTURA BORCHIATA gigante che si allaccia ("CLICK!") e si stringe:
-- "STRETTO!". La fibbia scricchiola... "SBENG!": salta, e le borchie schizzano via come popcorn.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLACK = Color3.fromRGB(30, 30, 34)
	local SILVER = Color3.fromRGB(210, 215, 225)
	local N = 10

	local function belt(ps, item)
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
		local sz = math.clamp(item.size or 1, 0.8, 1.4)
		local c1 = item.colors[1] or BLACK
		local c2 = item.colors[2] or SILVER
		local c = G.fxColor(item.fx, c2)
		local P = S.ground(G.pos(e))
		local C = P + UP * 3
		local O = G.pos(u) + UP * 1.5
		local st = { R = 7 * sz, fly = 0, pop = 0, a0 = math.random() * math.pi }
		local segs, studs = {}, {}
		for j = 1, N do
			segs[j] = S.part({ size = Vector3.new(0.4, 1.2, 1), color = c1, mat = "Fabric", transp = 1, life = 3.2 })
			studs[j] = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9) * sz, color = c2, mat = "Metal", life = 3.2 })
		end
		local buckle = S.part({ size = Vector3.new(0.5, 1.8, 1.6) * sz, color = c2, mat = "Metal", transp = 1, life = 3.2 })
		S.loop(function()
			if not studs[1].Parent then
				return false
			end
			local L = 2 * math.pi * st.R / N + 0.2
			for j = 1, N do
				local a = st.a0 + j * 2 * math.pi / N
				local rad = Vector3.new(math.cos(a), 0, math.sin(a))
				local p = C + rad * st.R
				if segs[j].Parent then
					segs[j].Size = Vector3.new(0.4, 1.2 * sz, L)
					segs[j].CFrame = CFrame.lookAt(p, p + Vector3.new(-rad.Z, 0, rad.X))
				end
				local sp = p + rad * 0.35
				if st.fly < 1 then
					sp = O:Lerp(sp, st.fly) + UP * (6 * 4 * st.fly * (1 - st.fly))
				elseif st.pop > 0 then
					sp = sp + rad * st.pop * 7 + UP * (6 * 4 * st.pop * (1 - st.pop))
				end
				studs[j].CFrame = CFrame.new(sp)
				if j == N and buckle.Parent then
					buckle.CFrame = CFrame.lookAt(p + rad * 0.3, p + rad * 2)
				end
			end
			return true
		end, 3.2)
		S.say(u.root, "BORCHIE, VIA!", c2, 0.8)
		S.warn(P, 3.5 * sz, 1.15, c)
		S.anim(0.5, function(a)
			st.fly = a
		end)
		S.seq({
			{ 0.5, function()
				for j = 1, N do
					segs[j].Transparency = 0
				end
				buckle.Transparency = 0
				S.show("label", C + UP * 4, { tx = "CLICK!", c = c2, size = 0.9 })
			end },
			{ 0.62, function()
				S.anim(0.5, function(a)
					st.R = (7 - 4.6 * S.ease.back(a)) * sz
				end)
			end },
			{ 1.15, function()
				if not u.alive then
					return
				end
				S.show("label", C + UP * 5, { tx = "STRETTO!", c = c2, size = 1.2 })
				S.hit(u, P, 3.5 * sz, 6 * k, { knock = 0, stun = 0.9, fx = item.fx, bag = bag })
				S.warn(P, 5.5 * sz, 0.75, c)
				S.say(C + UP * 6, "SCRICCHIOLA...", c1, 0.6)
				local R0 = st.R
				S.anim(0.7, function(a)
					st.R = R0 + math.sin(a * math.pi * 10) * 0.15 * sz
				end)
			end },
			{ 1.9, function()
				if not u.alive then
					return
				end
				S.show("label", C + UP * 5, { tx = "SBENG!", c = c, size = 1.4 })
				S.show("props", C, { c = c2, n = 8, mode = "ball" })
				S.hit(u, P, 5.5 * sz, 5 * k, { knock = 18, up = 22, fx = item.fx, bag = bag })
				for j = 1, N do
					S.fade(segs[j], 0.25)
				end
				S.fade(buckle, 0.25)
				S.anim(0.6, function(a)
					st.pop = a
				end)
			end },
			{ 2.55, function()
				for j = 1, N do
					if studs[j].Parent then
						S.fade(studs[j], 0.3)
					end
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
			belt(ps, item)
		end,
	}
end
