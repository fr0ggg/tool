-- VASCA CON I PIEDINI (stella S, mount): la vasca antica che corre a balzi e atterra con un tonfo resta. Ogni
-- tanto pero' si ferma e i suoi quattro PIEDINI D'ORO a zampa di leone se ne vanno per conto loro: "PIEDINI,
-- ANDATE!". Zampettano fino al nemico, "TIP TIP TIP!", lo circondano e a turno gli pestano i piedi, "PESTA!"
-- (il cerchio avvisa). Poi saltano tutti e quattro in alto insieme, "TUTTI INSIEME...", e giu': "PESTONE!".
-- Alla fine tornano di corsa sotto la vasca e si riattaccano: "CLIC! CLIC!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(230, 185, 60)

	local function feet(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cG = item.colors[2] or GOLD
		local c = G.fxColor(item.fx, cG)
		S.hold(me, 3)
		local A = S.ground(G.pos(me))
		local P = S.ground(G.pos(t))
		local d = G.flatDir(A, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3.3
		local home, ring, pos, lift = {}, {}, {}, {}
		local paw, claw = {}, {}
		for i = 1, 4 do
			local sx = (i <= 2) and 1 or -1
			local sz = (i % 2 == 1) and 1 or -1
			home[i] = A + side * 1.6 * sx + d * 2 * sz
			ring[i] = P + side * 2.8 * sx + d * 2.8 * sz
			pos[i] = home[i]
			lift[i] = 0
			paw[i] = S.part({ shape = "Ball", size = Vector3.new(1.1, 1, 1.3), color = cG, mat = "Metal", life = L })
			claw[i] = S.part({ shape = "Wedge", size = Vector3.new(1, 0.5, 0.6), color = cG, mat = "Metal", life = L })
		end
		local hop = 0
		S.loop(function(dt, tt)
			if not paw[1].Parent then
				return false
			end
			for i = 1, 4 do
				local face = G.flatDir(pos[i], P)
				if face.Magnitude < 0.1 then
					face = d
				end
				local y = 0.5 + lift[i] + math.abs(math.sin(tt * 14 + i)) * hop
				local cf = S.face(pos[i] + UP * y, face)
				paw[i].CFrame = cf
				claw[i].CFrame = cf * CFrame.new(0, -0.2, -0.75)
			end
			return S.alive(rec) and me.alive
		end, L)
		S.say(model, "PIEDINI, ANDATE!", cG, 0.7)
		hop = 0.5
		S.anim(0.55, function(a)
			for i = 1, 4 do
				pos[i] = home[i]:Lerp(ring[i], a)
			end
		end, function()
			hop = 0
		end)
		S.show("label", A:Lerp(P, 0.5) + UP * 4, { tx = "TIP TIP TIP!", c = cG, size = 0.7 })
		S.warn(P, 3.5, 1.9, c)
		for i = 1, 4 do
			G.after(0.75 + (i - 1) * 0.3, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				local r0 = ring[i]
				S.anim(0.25, function(a)
					pos[i] = r0:Lerp(P:Lerp(r0, 0.55), a)
					lift[i] = 2.5 * math.sin(a * math.pi)
				end)
			end, "piedino alza")
			G.after(1.0 + (i - 1) * 0.3, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				S.show("label", P + UP * (4 + i * 0.4), { tx = "PESTA!", c = cG, size = 0.6 + i * 0.1 })
				S.fx("thud", { pos = pos[i], r = 1.5 })
				S.hit(me, P, 3.5, 2.5 * k, { knock = 3, fx = item.fx, bag = rec })
			end, "piedino pesta")
		end
		S.seq({
			{ 1.9, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				S.say(P + UP * 7, "TUTTI INSIEME...", cG, 0.6)
				S.warn(P, 4.5, 0.6, c)
				S.anim(0.45, function(a)
					for i = 1, 4 do
						pos[i] = P:Lerp(ring[i], 0.45)
						lift[i] = 6 * S.ease.out(a)
					end
				end)
			end },
			{ 2.4, function()
				S.anim(0.1, function(a)
					for i = 1, 4 do
						lift[i] = 6 * (1 - a)
					end
				end)
			end },
			{ 2.5, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				S.show("label", P + UP * 7, { tx = "PESTONE!", c = c, size = 1.4 })
				S.fx("quake", { pos = P, r = 5 })
				S.show("ring", P + UP, { c = cG, r = 5 })
				S.hit(me, P, 4.5, 8 * k, { knock = 22, up = 14, stun = 0.4, fx = item.fx, bag = rec })
			end },
			{ 2.6, function()
				hop = 0.5
				local from = {}
				for i = 1, 4 do
					from[i] = pos[i]
				end
				S.anim(0.35, function(a)
					for i = 1, 4 do
						pos[i] = from[i]:Lerp(home[i], a)
					end
				end, function()
					S.show("label", A + UP * 5, { tx = "CLIC! CLIC!", c = cG, size = 0.8 })
					for i = 1, 4 do
						S.fade(paw[i], 0.15)
						S.fade(claw[i], 0.15)
					end
				end)
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			if not u.model then
				return
			end
			u.special = {
				every = 7,
				range = 30,
				pause = 3,
				next = G.now() + 0.5,
				fn = function(me, t)
					return feet(me, t, rec)
				end,
			}
		end,
	}
end
