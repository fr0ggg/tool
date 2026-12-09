-- AVATAR (stella G, trasformazione): entri nel tuo eroe digitale come sempre. Appena dentro, sopra di te
-- si accende una MANO-OLOGRAMMA gigante che saluta tutti ("CIAO CIAO!"), poi chiude il pugno e alza il
-- pollice: "+1". Vola sopra il nemico piu' vicino (cerchio d'avviso) e scende come un timbro: "MI PIACE!",
-- con una pioggia di cuoricini. Chi e' preso resta li' intontito a fissare il pollice.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local HOLO = Color3.fromRGB(80, 200, 255)
	local HEART = Color3.fromRGB(255, 90, 140)

	local function emote(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, item.colors[2] or HOLO)
		local hand = {}
		hand.palm = S.part({ size = Vector3.new(3, 3.2, 0.9), color = c, neon = true, transp = 0.35, life = 3.2 })
		for i = 1, 4 do
			hand[i] = S.part({ size = Vector3.new(0.62, 2, 0.62), color = c, neon = true, transp = 0.35, life = 3.2 })
		end
		hand.thumb = S.part({ size = Vector3.new(0.75, 1.8, 0.75), color = c, neon = true, transp = 0.35, life = 3.2 })
		-- cf = posizione del palmo, roll = saluto, fist = 0 aperta / 1 pugno col pollice su
		local function pose(cf, roll, fist)
			if not hand.palm.Parent then
				return
			end
			local base = cf * CFrame.Angles(0, 0, roll)
			hand.palm.CFrame = base
			for i = 1, 4 do
				local knuckle = base * CFrame.new(-1.15 + (i - 1) * 0.77, 1.6, 0)
				hand[i].CFrame = knuckle * CFrame.Angles(math.rad(-160) * fist, 0, 0) * CFrame.new(0, 1, 0)
			end
			hand.thumb.CFrame = base * CFrame.new(-1.9, -0.2 + 1.2 * fist, 0) * CFrame.Angles(0, 0, math.rad(40) * (1 - fist)) * CFrame.new(0, 0.6, 0)
		end
		local face = S.dir(u, ps.aim)
		local function above()
			return S.face(G.pos(u) + UP * 7 - face * 0.5, face)
		end
		S.say(u.model, "CIAO CIAO!", c, 0.9)
		S.anim(0.9, function(a)
			if u.alive then
				pose(above(), math.sin(a * math.pi * 4) * 0.45, math.max(0, a - 0.7) / 0.3)
			end
		end)
		local e = S.enemy(u, 45)
		if not e then
			S.seq({ { 0.9, function()
				for _, p in pairs(hand) do
					S.fade(p, 0.4)
				end
			end } })
			return
		end
		local P
		S.seq({
			{ 0.9, function()
				if not (u.alive and e.alive) then
					return
				end
				P = S.ground(G.pos(e))
				S.show("label", G.pos(u) + UP * 10, { tx = "+1", c = c })
				S.warn(P, 4.5, 0.9, c)
				local from = above()
				S.anim(0.6, function(a)
					local p = from.Position:Lerp(P + UP * 9, S.ease.inOut(a))
					pose(S.face(p, face), 0, 1)
				end)
			end },
			{ 1.6, function()
				if not P then
					return
				end
				S.anim(0.2, function(a)
					pose(S.face(P + UP * (9 - 6 * a * a), face), 0, 1)
				end)
			end },
			{ 1.8, function()
				if not (P and u.alive) then
					return
				end
				S.shake(P, 1)
				S.show("label", P + UP * 6, { tx = "MI PIACE!", c = HEART })
				S.show("glyphs", P + UP * 2, { tx = "<3", c = HEART, n = 6, mode = "burst", dur = 0.9 })
				local _, list = S.hit(u, P, 4.5, 12 * k, { knock = 30, up = 12, stun = 0.5, fx = item.fx, bag = bag })
				for i = 1, #list do
					S.show("glyphs", list[i].u, { tx = "*", c = c, n = 3, mode = "orbit", dur = 1 })
				end
				for _, p in pairs(hand) do
					S.fade(p, 0.5)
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
			emote(ps, item)
		end,
	}
end
