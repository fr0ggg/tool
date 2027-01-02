-- ACCHIAPPARELLA (stella K, melee): ogni tocco blocca il nemico per un attimo, come sempre. Al primo colpo
-- e poi ogni quinto, ai suoi due lati spuntano da terra due MANONE su una molla che agitano le dita:
-- "CE L'HAI TU!". Giocano ad acchiapparella con lui: tap da destra ("TOCCATO!"), tap da sinistra
-- ("RITOCCATO!"), e lui sbanda da una all'altra. Finale: "PRESO!", le due mani lo acchiappano insieme e lo
-- lanciano in aria tra i coriandoli.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SKIN = Color3.fromRGB(240, 200, 160)
	local SKY = Color3.fromRGB(90, 180, 255)

	local function play(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 30)
		if not e then
			return
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[2] or SKY)
		local skin = item.colors[1] or SKIN
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local hands = {}
		for i = 1, 2 do
			local s = (i == 1) and 1 or -1
			hands[i] = {
				s = s,
				push = 0,
				palm = S.part({ size = Vector3.new(0.6, 2.4, 2), color = skin, life = 3.2 }),
				thumb = S.part({ size = Vector3.new(0.5, 1, 0.5), color = skin, life = 3.2 }),
				spring = S.part({ shape = "Cylinder", size = Vector3.new(3, 0.5, 0.5), color = c, mat = "Metal", life = 3.2 }),
			}
		end
		local st = { rise = 0 }
		S.loop(function(dt, t)
			if not hands[1].palm.Parent then
				return false
			end
			for i = 1, 2 do
				local h = hands[i]
				local dist = 4.5 - 3.2 * h.push
				local base = P + side * h.s * 4.5 + UP * (st.rise * 3 - 3)
				local hp = P + side * h.s * dist + UP * (st.rise * 3.6 - 1.2)
				local wig = math.sin(t * 18 + i) * 0.2 * (1 - h.push)
				local f = CFrame.lookAt(hp, hp + side * h.s) * CFrame.Angles(0, math.pi / 2, wig)
				h.palm.CFrame = f
				h.thumb.CFrame = f * CFrame.new(0, -0.4, (h.s > 0) and -1.2 or 1.2) * CFrame.Angles(wig * 2, 0, 0)
				local mid = (base + hp - UP * 1.2) / 2
				local len = math.max(0.5, (hp - UP * 1.2 - base).Magnitude)
				h.spring.Size = Vector3.new(len, 0.5 + math.abs(math.sin(t * 25)) * 0.2, 0.5)
				h.spring.CFrame = CFrame.lookAt(mid, hp) * CFrame.Angles(0, math.pi / 2, 0)
			end
			return true
		end, 3.2)
		S.anim(0.3, function(a)
			st.rise = S.ease.back(a)
		end)
		S.say(P + UP * 6, "CE L'HAI TU!", c, 0.9)
		S.warn(P, 3.5, 0.75, c)
		local function tap(i, txt, at)
			local h = hands[i]
			S.anim(0.3, function(a)
				h.push = math.sin(a * math.pi)
			end)
			S.seq({ { 0.15, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 5, { tx = txt, c = c, size = 1 })
				S.hit(u, P + side * h.s * 1.2, 3.5, 3 * k, { knock = 16, stun = 0.3, fx = item.fx, bag = w })
				if at then
					S.warn(P, 3.5, at, c)
				end
			end } })
		end
		S.seq({
			{ 0.6, function()
				tap(1, "TOCCATO!", 0.75)
			end },
			{ 1.35, function()
				tap(2, "RITOCCATO!", 0.9)
			end },
			{ 2.2, function()
				if not u.alive then
					return
				end
				S.anim(0.25, function(a)
					hands[1].push = a
					hands[2].push = a
				end)
			end },
			{ 2.4, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "PRESO!", c = Color3.fromRGB(255, 230, 90), size = 1.3 })
				S.show("confetti", P + UP * 3, { c = c, c2 = skin, n = 14 })
				S.hit(u, P, 3.5, 6 * k, { knock = 6, up = 30, stun = 0.6, fx = item.fx, bag = w })
				st.rise = 1
			end },
			{ 2.7, function()
				S.anim(0.4, function(a)
					st.rise = 1 - a
				end)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 5 ~= 1 or G.now() - (w.acchT or -10) < 3 then
				return
			end
			w.acchT = G.now()
			play(ps, item, w)
		end,
	}
end
