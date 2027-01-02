-- CITTADINI IN FUGA (stella Q, summon): la folla di passanti che corre di qua e di la' confonde i nemici,
-- come sempre. Ma ogni tanto passa il CARRETTINO DEI GELATI: "DLIN DLIN! GELATI!". Il carrettino gira
-- attorno al nemico e tutti i cittadini gli corrono dietro in fila ("ASPETTA!", "UN CONO!"), poi frena di
-- colpo: "FRENATA!" e la fila gli finisce addosso tutta in un mucchio (il cerchio e' l'avviso). Il gelataio
-- ride e lancia coni per tutti: uno si spiaccica sulla testa del nemico, "SPLOF!". Poi riparte suonando.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CART = Color3.fromRGB(250, 245, 235)
	local PINK = Color3.fromRGB(255, 150, 190)
	local MINT = Color3.fromRGB(140, 230, 200)
	local CONE = Color3.fromRGB(215, 160, 90)
	local SHOUTS = { "GELATOOO!", "ASPETTA!", "UN CONO!", "IO PRIMA!", "FRAGOLA!", "PISTACCHIO!" }

	local function chase(rec, t)
		local item = rec.item
		local k = S.mul(item)
		local cP = item.colors[1] or PINK
		local cM = item.colors[2] or MINT
		local c = G.fxColor(item.fx, cP)
		local P = S.ground(G.pos(t))
		local crowd = {}
		for i = 1, #(rec.units or {}) do
			local m = rec.units[i]
			if m and m.alive and #crowd < 5 then
				crowd[#crowd + 1] = m
				S.hold(m, 3.4)
			end
		end
		if #crowd == 0 then
			return false
		end
		local R = 7.5
		local L = 4.2
		local box = S.part({ size = Vector3.new(3, 2, 1.8), color = CART, life = L })
		local stripe = S.part({ size = Vector3.new(3.05, 0.5, 1.85), color = cP, life = L })
		local pole = S.part({ size = Vector3.new(0.2, 3, 0.2), color = Color3.fromRGB(200, 200, 200), mat = "Metal", life = L })
		local umb = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 4.4, 4.4), color = cM, life = L })
		local wh1 = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 1.2, 1.2), color = Color3.fromRGB(60, 60, 70), life = L })
		local wh2 = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 1.2, 1.2), color = Color3.fromRGB(60, 60, 70), life = L })
		local st = { th = 0, r = R, pos = nil, face = Vector3.new(0, 0, 1) }
		local function onRing(th, r)
			return S.ground(P + Vector3.new(math.cos(th), 0, math.sin(th)) * r)
		end
		local hide = CFrame.new(0, -500, 0)
		box.CFrame = hide
		S.loop(function(dt, tt)
			if not box.Parent then
				return false
			end
			if not st.pos then
				return true
			end
			local F = CFrame.lookAt(st.pos, st.pos + st.face)
			local bob = math.abs(math.sin(tt * 12)) * 0.15
			box.CFrame = F * CFrame.new(0, 1.8 + bob, 0) * CFrame.Angles(0, math.pi / 2, 0)
			stripe.CFrame = F * CFrame.new(0, 2.2 + bob, 0) * CFrame.Angles(0, math.pi / 2, 0)
			pole.CFrame = F * CFrame.new(0, 4.3 + bob, 0)
			umb.CFrame = F * CFrame.new(0, 5.8 + bob, 0) * CFrame.Angles(0, tt * 2, math.pi / 2)
			wh1.CFrame = F * CFrame.new(-1, 0.6, 0) * CFrame.Angles(tt * 8, 0, 0)
			wh2.CFrame = F * CFrame.new(1, 0.6, 0) * CFrame.Angles(tt * 8, 0, 0)
			return S.alive(rec)
		end, L)
		local a0 = math.random() * math.pi * 2
		st.pos = onRing(a0, R)
		S.say(box, "DLIN DLIN! GELATI!", cP, 1)
		for i = 1, #crowd do
			S.say(crowd[i].model, SHOUTS[((i + math.random(0, 5)) % #SHOUTS) + 1], cM, 0.8)
		end
		S.warn(P, 4.5, 1.65, c)
		-- giro attorno al nemico: il carretto davanti, la fila dietro
		S.anim(1.5, function(a)
			if not S.alive(rec) then
				return
			end
			st.th = a0 + a * math.pi * 1.6
			st.pos = onRing(st.th, R)
			st.face = Vector3.new(-math.sin(st.th), 0, math.cos(st.th))
			for i = 1, #crowd do
				local m = crowd[i]
				if m.alive then
					m.pos = onRing(st.th - i * 0.42, R + ((i % 2 == 0) and 0.8 or -0.8))
					m.facing = st.face
					m.hover = math.abs(math.sin(a * 20 + i)) * 0.8
				end
			end
		end)
		S.seq({
			{ 1.5, function()
				S.show("label", st.pos + UP * 7, { tx = "FRENATA!", c = cP, size = 1.1 })
				S.show("smoke", st.pos, { c = Color3.fromRGB(220, 220, 220), n = 4 })
				for i = 1, #crowd do
					local m = crowd[i]
					if m.alive then
						local p0 = m.pos
						local p1 = S.ground(P + Vector3.new(math.cos(i * 1.3), 0, math.sin(i * 1.3)) * 1.8)
						S.anim(0.25, function(a)
							if m.alive then
								m.pos = p0:Lerp(p1, a)
								m.hover = math.sin(a * math.pi) * 2
							end
						end)
					end
				end
			end },
			{ 1.75, function()
				if not S.alive(rec) then
					return
				end
				local u = crowd[1]
				if not (u and u.alive) then
					return
				end
				S.show("label", P + UP * 6, { tx = "MUCCHIO!", c = cM, size = 1.3 })
				S.show("glyphs", P + UP * 4, { tx = "*", c = Color3.fromRGB(255, 230, 90), n = 6, mode = "orbit" })
				S.hit(u, P, 4.5, 4 * k, { knock = 8, stun = 0.7, fx = item.fx, bag = rec })
			end },
			{ 1.95, function()
				if not S.alive(rec) then
					return
				end
				S.say(box, "UN CONO PER TUTTI!", cP, 0.8)
				S.warn(P, 3, 0.75, c)
				for j = 1, 2 do
					local cone = S.part({ shape = "Wedge", size = Vector3.new(0.9, 1.6, 0.9), color = CONE, life = 1.2 })
					local scoop = S.part({ shape = "Ball", size = Vector3.new(1.3, 1.3, 1.3), color = (j == 1) and cP or cM, life = 1.2 })
					local from = st.pos + UP * 4
					local to = P + UP * (1 + j)
					S.anim(0.7, function(a)
						local p = from:Lerp(to, a) + UP * math.sin(a * math.pi) * 6
						if cone.Parent then
							cone.CFrame = CFrame.new(p) * CFrame.Angles(math.pi + a * 6, 0, 0)
							scoop.CFrame = CFrame.new(p + UP * 0.9)
						end
					end, function()
						S.fade(cone, 0.3)
						S.fade(scoop, 0.3)
					end)
				end
			end },
			{ 2.7, function()
				if not S.alive(rec) then
					return
				end
				local u = crowd[1]
				if not (u and u.alive) then
					return
				end
				S.show("label", P + UP * 7, { tx = "SPLOF!", c = cP, size = 1.4 })
				S.show("props", P + UP * 3, { c = cP, n = 8, mode = "ball" })
				S.hit(u, P, 3, 5 * k, { knock = 6, freeze = 0.7, fx = item.fx, bag = rec })
				for i = 2, #crowd do
					if crowd[i].alive then
						S.say(crowd[i].model, "GNAM!", cM, 0.6)
					end
				end
			end },
			{ 3.1, function()
				local p0 = st.pos
				local away = st.face
				S.say(box, "DLIN DLIN!", cP, 0.6)
				S.anim(0.9, function(a)
					st.pos = S.ground(p0 + away * 14 * a)
				end, function()
					S.fade(box, 0.2)
					S.fade(stripe, 0.2)
					S.fade(pole, 0.2)
					S.fade(umb, 0.2)
					S.fade(wh1, 0.2)
					S.fade(wh2, 0.2)
				end)
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 35,
				pause = 3.4,
				fn = function(me, t)
					if G.now() < (rec.chaseT or 0) or not S.alive(rec) then
						return false
					end
					rec.chaseT = G.now() + 7
					return chase(rec, t)
				end,
			}
		end,
	}
end
