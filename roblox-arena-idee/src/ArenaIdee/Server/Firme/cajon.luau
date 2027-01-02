-- CAJON (stella I, melee): le manate che rimbombano restano. Al primo colpo e poi ogni terzo, "SIEDITI!":
-- un cajon gigante scivola per terra lungo la riga accesa e si infila sotto il nemico, che ci resta seduto
-- sopra, fermo. Due grandi mani battono sul davanti "TUM... PA! TUM... PA!" e a ogni PA il sedile lo fa
-- saltellare; all'ultimo "PAM!" la cassa fa da molla, il coperchio salta e lo spara in aria.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(215, 175, 120)
	local BLACK = Color3.fromRGB(30, 28, 30)
	local SKIN = Color3.fromRGB(240, 200, 160)

	local function seat(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 40)
		if not e then
			return
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[1] or WOOD)
		local P = S.ground(G.pos(e))
		local A = S.ground(G.pos(u))
		local d = G.flatDir(A, P)
		if d.Magnitude < 0.1 then
			return
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local box = S.part({ size = Vector3.new(2.8, 3, 2.8), color = c, mat = "Wood", life = 3.4 })
		local face = S.part({ size = Vector3.new(2.6, 2.8, 0.15), color = item.colors[2] or BLACK, mat = "Wood", life = 3.4 })
		local top = S.part({ size = Vector3.new(3, 0.3, 3), color = c, mat = "Wood", life = 3.4 })
		local hands = {}
		for i = 1, 2 do
			hands[i] = S.part({ size = Vector3.new(1.4, 1.9, 0.5), color = SKIN, transp = 1, life = 3.4 })
		end
		local st = { pos = A + d * 2, lid = 0, hand = { 0, 0 } }
		S.loop(function(dt, t)
			if not box.Parent then
				return false
			end
			local cf = S.face(st.pos + UP * 1.5, d)
			box.CFrame = cf
			-- il davanti (la tavola che suona) guarda verso di te
			face.CFrame = cf * CFrame.new(0, 0, 1.45)
			top.CFrame = cf * CFrame.new(0, 1.6 + st.lid, 0) * CFrame.Angles(st.lid * 0.3, 0, 0)
			for i = 1, 2 do
				local s = (i == 1) and -1 or 1
				local back = 2.6 - st.hand[i] * 1.9
				hands[i].CFrame = cf * CFrame.new(s * 0.7, 0.3 + (1 - st.hand[i]) * 0.6, 1.45 + back) * CFrame.Angles(-0.3 + st.hand[i] * 0.3, 0, 0)
			end
			return t < 3.3
		end, 3.4)
		S.say(u.model, "SIEDITI!", c, 0.8)
		S.warn(P, 3.5, 0.7, c)
		S.fx("line", { c = c, from = A + d * 2 + UP * 0.2, to = P + UP * 0.2, w = 1 })
		local from = st.pos
		S.seq({
			{ 0.2, function()
				S.anim(0.5, function(a)
					st.pos = from:Lerp(P, S.ease.inOut(a))
				end)
			end },
			{ 0.7, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 5, { tx = "SEDUTO!", c = c, size = 0.9 })
				S.hit(u, P, 3.5, 2 * k, { knock = 0, up = 4, stun = 1.7, fx = item.fx, bag = w })
				hands[1].Transparency = 0
				hands[2].Transparency = 0
				S.warn(P, 3.5, 1.2, c)
			end },
		})
		local function slap(i, word, dmg)
			if not (u.alive and box.Parent) then
				return
			end
			S.anim(0.14, function(a)
				st.hand[i] = math.sin(a * math.pi)
			end)
			S.show("label", P + UP * (4 + i), { tx = word, c = c, size = dmg and 0.9 or 0.6 })
			if dmg then
				S.anim(0.2, function(a)
					st.lid = math.sin(a * math.pi) * 0.5
				end)
				S.hit(u, P, 3.5, dmg * k, { knock = 0, up = 10, fx = item.fx, bag = w })
			end
		end
		S.seq({
			{ 1.0, function() slap(1, "TUM") end },
			{ 1.25, function() slap(2, "PA!", 2.5) end },
			{ 1.55, function() slap(1, "TUM") end },
			{ 1.8, function()
				slap(2, "PA!", 2.5)
				S.warn(P, 4.5, 0.7, c)
			end },
			{ 2.5, function()
				if not (u.alive and box.Parent) then
					return
				end
				st.hand[1] = 1
				st.hand[2] = 1
				S.show("label", P + UP * 7, { tx = "PAM!", c = c, size = 1.4 })
				S.fx("pulse", { c = c, pos = P + UP, r = 5 })
				S.hit(u, P, 4.5, 6 * k, { knock = 10, up = 42, fx = item.fx, bag = w })
				S.anim(0.4, function(a)
					st.lid = a * 5
				end)
			end },
			{ 2.9, function()
				S.fade(box, 0.35)
				S.fade(face, 0.35)
				S.fade(top, 0.35)
				S.fade(hands[1], 0.3)
				S.fade(hands[2], 0.3)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 or G.now() - (w.cajonT or -10) < 3.2 then
				return
			end
			w.cajonT = G.now()
			seat(ps, item, w)
		end,
	}
end
