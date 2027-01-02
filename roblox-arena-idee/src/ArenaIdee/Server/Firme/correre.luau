-- CORRERE (stella R, buff): le gambe vanno a mille e corri piu' veloce, come sempre. In piu' sotto il nemico
-- spunta un TAPIS ROULANT col nastro che comincia a scorrere (il cerchio e' l'avviso), e davanti a lui due
-- scarpe da corsa senza nessuno dentro corrono sul posto: "CORRI, CORRI!". Il display sale, "VEL. 5" (uno
-- strattone all'indietro), poi "VEL. MAX!": il nastro va a razzo e lo spara giu' dal fondo, "ZOOOM!".
-- Le scarpe si fermano col fiatone: "FIUU... CHE ALLENAMENTO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(220, 50, 50)
	local WHITE = Color3.fromRGB(245, 245, 245)
	local BELT = Color3.fromRGB(45, 45, 50)
	local GREY = Color3.fromRGB(150, 155, 165)
	local LEN = 12

	local function mill(ps, item)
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
		local cR = item.colors[1] or RED
		local cW = item.colors[2] or WHITE
		local c = G.fxColor(item.fx, cR)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local F = S.face(P, d)
		local L = 3.4
		local belt = S.part({ size = Vector3.new(5, 0.5, LEN), color = BELT, mat = "Fabric", life = L })
		local rails = {}
		for i = 1, 2 do
			rails[i] = S.part({ size = Vector3.new(0.5, 0.9, LEN + 0.6), color = GREY, mat = "Metal", life = L })
		end
		local stripes = {}
		for i = 1, 4 do
			stripes[i] = S.part({ size = Vector3.new(4.6, 0.08, 0.5), color = cW, life = L })
		end
		local post = S.part({ size = Vector3.new(0.4, 4, 0.4), color = GREY, mat = "Metal", life = L })
		local panel = S.part({ size = Vector3.new(3, 1.4, 0.4), color = BELT, life = L })
		local screen = S.part({ size = Vector3.new(2.4, 0.8, 0.1), color = c, neon = true, life = L })
		local shoes = {}
		for i = 1, 2 do
			shoes[i] = {
				S.part({ size = Vector3.new(1.2, 0.4, 2.6), color = cW, life = L }),
				S.part({ size = Vector3.new(1.1, 0.9, 2), color = cR, life = L }),
			}
		end
		-- y: salita da terra; off: scorrimento delle righe; spd: velocita' del nastro; run: passo delle scarpe
		local st = { y = -2, off = 0, spd = 0, run = 0, ph = 0 }
		S.loop(function(dt, t)
			if not belt.Parent then
				return false
			end
			st.off = (st.off + st.spd * dt) % LEN
			st.ph = st.ph + st.run * dt
			local B = F * CFrame.new(0, 0.25 + st.y, 0)
			belt.CFrame = B
			rails[1].CFrame = B * CFrame.new(-2.75, 0.2, 0)
			rails[2].CFrame = B * CFrame.new(2.75, 0.2, 0)
			for i = 1, 4 do
				local z = LEN / 2 - ((i - 1) * LEN / 4 + st.off) % LEN
				stripes[i].CFrame = B * CFrame.new(0, 0.27, z)
			end
			post.CFrame = B * CFrame.new(0, 2, LEN / 2 + 0.4)
			panel.CFrame = B * CFrame.new(0, 4, LEN / 2 + 0.4) * CFrame.Angles(-0.4, 0, 0)
			screen.CFrame = panel.CFrame * CFrame.new(0, 0, -0.25)
			for i = 1, 2 do
				local s = (i == 1) and 1 or -1
				local w = math.sin(st.ph + (i - 1) * math.pi)
				local cf = B * CFrame.new(s * 0.8, 0.45 + math.max(0, w) * 1.1, 3 + w * 1.2) * CFrame.Angles(math.max(0, w) * 0.5, math.pi, 0)
				shoes[i][1].CFrame = cf
				shoes[i][2].CFrame = cf * CFrame.new(0, 0.6, 0.3)
			end
			return u.alive
		end, L)
		S.anim(0.3, function(a)
			st.y = -2 * (1 - S.ease.out(a))
		end)
		S.warn(P, 4, 0.9, c)
		st.spd = 4
		st.run = 9
		S.say(shoes[1][2], "CORRI, CORRI!", cR, 0.9)
		S.seq({
			{ 0.9, function()
				if not u.alive then
					return
				end
				st.spd = 14
				st.run = 15
				S.show("label", panel.Position + UP * 1.5, { tx = "VEL. 5", c = c, size = 0.9 })
				-- il colpo parte da davanti: lo strattone lo porta verso il fondo del nastro
				S.hit(u, P - d * 3, 4.5, 4 * k, { knock = 12, slow = 1, fx = item.fx, bag = bag })
			end },
			{ 1.05, function()
				S.warn(P + d * 1.5, 5, 0.75, c)
				S.say(panel, "ATTENZIONE...", cW, 0.6)
			end },
			{ 1.8, function()
				if not u.alive then
					return
				end
				st.spd = 45
				st.run = 24
				S.show("label", panel.Position + UP * 1.5, { tx = "VEL. MAX!", c = c, size = 1.2 })
				S.show("label", P + d * 5 + UP * 4, { tx = "ZOOOM!", c = cW, size = 1.3 })
				S.show("smoke", P + d * 6 + UP, { c = cW, n = 6 })
				S.hit(u, P - d * 4, 6, 9 * k, { knock = 34, up = 14, fx = item.fx, bag = bag })
			end },
			{ 2.4, function()
				st.spd = 3
				st.run = 2
				S.say(shoes[2][2], "FIUU... CHE ALLENAMENTO!", cW, 0.9)
			end },
			{ 2.9, function()
				S.anim(0.4, function(a)
					st.y = -2.2 * a
				end)
				for i = 1, 2 do
					S.fade(shoes[i][1], 0.4)
					S.fade(shoes[i][2], 0.4)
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
				mill(ps, item)
			end, "correre")
		end,
	}
end
