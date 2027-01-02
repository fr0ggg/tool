-- SMERALDO (stella S, aura): la luce verde che cura chi ti sta vicino resta. In piu' lanci lo smeraldo
-- come un seme: vola sul nemico e si pianta per terra, "PIANTATO!" (il cerchio e' l'avviso). Da li' spunta
-- di colpo una PIANTINA DI CRISTALLO verde che cresce dritta sotto di lui e lo solleva, "CRESCE!", apre due
-- foglie di vetro e in cima sboccia un fiore di smeraldo: "TINTINN!", i petali scoppiano in schegge verdi
-- che volano tutto attorno.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREEN = Color3.fromRGB(40, 190, 110)
	local LIGHT = Color3.fromRGB(140, 240, 170)
	local NP = 6

	local function go(ps, item)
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
		local cG = item.colors[1] or GREEN
		local cL = item.colors[2] or LIGHT
		local c = G.fxColor(item.fx, cG)
		local P = S.ground(G.pos(e))
		local L = 3.3
		local seed = S.part({ size = Vector3.new(1.4, 1.4, 1.4), color = cG, mat = "Glass", life = L })
		local stem = S.part({ shape = "Cylinder", size = Vector3.new(0.1, 0.9, 0.9), color = cL, mat = "Glass", transp = 0.15, life = L })
		local leaves, petals = {}, {}
		for i = 1, 2 do
			leaves[i] = S.part({ size = Vector3.new(2.6, 0.25, 1.3), color = cL, mat = "Glass", transp = 0.2, life = L })
		end
		for i = 1, NP do
			petals[i] = S.part({ size = Vector3.new(1.8, 0.3, 1), color = cG, mat = "Glass", life = L })
		end
		-- h = altezza dello stelo, leaf = apertura foglie (0 chiuse, 1 aperte), bud/open = fiore in cima
		local st = { h = 0, leaf = 0, bud = 0, open = 0, free = false }
		S.loop(function(dt, t)
			if not stem.Parent then
				return false
			end
			local h = st.h
			stem.Size = Vector3.new(math.max(0.1, h), 0.9, 0.9)
			stem.CFrame = CFrame.new(P + UP * (h / 2)) * CFrame.Angles(0, 0, math.pi / 2)
			for i = 1, 2 do
				local y = h * (0.35 + 0.25 * i)
				local ang = 1.4 - 1.1 * st.leaf
				leaves[i].Transparency = h > 1 and 0.2 or 1
				leaves[i].CFrame = CFrame.new(P + UP * y) * CFrame.Angles(0, i * math.pi + t * 0.5, 0) * CFrame.Angles(0, 0, ang) * CFrame.new(1.3, 0, 0)
			end
			if not st.free then
				local tp = P + UP * (h + 0.4)
				for i = 1, NP do
					local s = st.bud
					petals[i].Size = Vector3.new(math.max(0.1, 1.8 * s), 0.3, math.max(0.1, s))
					petals[i].Transparency = s > 0.05 and 0 or 1
					local tilt = 1.3 - 1.2 * st.open
					petals[i].CFrame = CFrame.new(tp) * CFrame.Angles(0, i * 2 * math.pi / NP + t, 0) * CFrame.Angles(0, 0, tilt) * CFrame.new(0.9 * s, 0, 0)
				end
			end
			return u.alive
		end, L)
		S.say(u.root, "TI PIANTO!", cG, 0.6)
		S.warn(P, 3.5, 1.0, c)
		S.fly(seed, G.pos(u) + UP * 3, P + UP * 0.6, 0.5, 6)
		S.seq({
			{ 0.55, function()
				S.show("label", P + UP * 4, { tx = "PIANTATO!", c = cG, size = 0.8 })
				S.fx("thud", { pos = P, r = 2 })
				S.anim(0.3, function(a)
					seed.CFrame = CFrame.new(P + UP * (0.6 - 0.9 * a)) * CFrame.Angles(0, a * 4, 0.6)
				end)
			end },
			{ 1.0, function()
				S.fade(seed, 0.2)
				S.anim(0.35, function(a)
					st.h = 8 * S.ease.back(a)
				end)
				if u.alive then
					S.show("label", P + UP * 9, { tx = "CRESCE!", c = cL, size = 1 })
					S.hit(u, P, 3.5, 6 * k, { knock = 4, up = 34, fx = item.fx, bag = bag })
				end
			end },
			{ 1.3, function()
				S.anim(0.35, function(a)
					st.leaf = S.ease.back(a)
				end)
				S.anim(0.4, function(a)
					st.bud = a
				end)
			end },
			{ 1.45, function()
				S.warn(P, 5, 0.7, c)
				S.say(P + UP * 11, "...", cG, 0.6)
			end },
			{ 2.15, function()
				S.anim(0.15, function(a)
					st.open = a
				end)
				if not u.alive then
					return
				end
				S.show("label", P + UP * 11, { tx = "TINTINN!", c = cG, size = 1.3 })
				S.show("sparkle", P + UP * 8, { c = cL, n = 14 })
				S.hit(u, P, 5, 7 * k, { knock = 14, slow = 1.2, fx = item.fx, bag = bag })
			end },
			{ 2.3, function()
				st.free = true
				for i = 1, NP do
					local a = i * 2 * math.pi / NP
					local to = S.ground(P + Vector3.new(math.cos(a), 0, math.sin(a)) * 7) + UP * 0.3
					S.fly(petals[i], petals[i].Position, to, 0.45, 3)
				end
			end },
			{ 2.8, function()
				S.fade(stem, 0.4)
				for i = 1, 2 do
					S.fade(leaves[i], 0.4)
				end
				for i = 1, NP do
					S.fade(petals[i], 0.4)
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
			G.after(0.2, function()
				go(ps, item)
			end, "smeraldo")
		end,
	}
end
