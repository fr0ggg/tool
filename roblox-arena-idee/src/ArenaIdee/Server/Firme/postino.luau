-- POSTINO (stella F, shoot): le lettere affilate partono come sempre. Al primo colpo e poi ogni tre, davanti
-- al nemico spunta da terra una PORTA D'INGRESSO con la buca delle lettere: "DIN DON! POSTA ARRETRATA!".
-- Lo sportellino si alza e dalla fessura esce un getto di buste a raffica, "FRRRRT!", tutte su di lui
-- (il cerchio avvisa). Poi la buca trema, "SCRICCH...", e ne schizza fuori pure il PACCO grosso: "PACCO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local DOOR = Color3.fromRGB(120, 70, 40)
	local BRASS = Color3.fromRGB(220, 180, 70)
	local PAPER = Color3.fromRGB(245, 240, 225)
	local BOX = Color3.fromRGB(190, 140, 80)

	local function door(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local cR = item.colors[2] or Color3.fromRGB(210, 35, 35)
		local c = G.fxColor(item.fx, cR)
		local P = S.ground(G.pos(e))
		local f = G.flatDir(G.pos(u), P)
		if f.Magnitude < 0.1 then
			f = Vector3.new(0, 0, -1)
		end
		local D = P - f * 7
		local R = 3.2
		local L = 2.8
		local slab = S.part({ size = Vector3.new(4, 7, 0.5), color = DOOR, mat = "Wood", life = L })
		local trim = S.part({ size = Vector3.new(4.6, 0.5, 0.7), color = cR, life = L })
		local knob = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = BRASS, mat = "Metal", life = L })
		local flap = S.part({ size = Vector3.new(1.8, 0.5, 0.12), color = BRASS, mat = "Metal", life = L })
		-- y = quanto e' uscita da terra, flap = sportellino (0..1), wob = tremito
		local st = { y = -7, flap = 0, wob = 0 }
		S.loop(function(dt, t)
			if not slab.Parent then
				return false
			end
			local shake = math.sin(t * 50) * 0.08 * st.wob
			local cf = S.face(D + UP * (3.5 + st.y), f) * CFrame.Angles(0, 0, shake)
			slab.CFrame = cf
			trim.CFrame = cf * CFrame.new(0, 3.6, 0)
			knob.CFrame = cf * CFrame.new(1.4, -0.5, -0.35)
			flap.CFrame = cf * CFrame.new(0, 0.55, -0.32) * CFrame.Angles(-st.flap * 1.4, 0, 0) * CFrame.new(0, -0.25, 0)
			return t < L
		end, L)
		S.anim(0.25, function(a)
			st.y = -7 * (1 - S.ease.back(a))
		end)
		S.say(D + UP * 8.5, "DIN DON! POSTA ARRETRATA!", PAPER, 0.9)
		S.warn(P, R, 0.75, c)
		local mouth = D + f * 0.6 + UP * 4
		S.seq({
			-- il getto di buste
			{ 0.45, function()
				S.anim(0.15, function(a)
					st.flap = a
				end)
				for i = 1, 10 do
					G.after(i * 0.07, function()
						local env = S.part({ size = Vector3.new(1, 0.1, 0.7), color = PAPER, life = 0.5 })
						local to = P + UP * (1 + math.random() * 2.5) + Vector3.new(math.random(-10, 10) / 10, 0, math.random(-10, 10) / 10)
						S.fly(env, mouth, to, 0.3, 0.5, nil, 2)
					end, "postino busta")
				end
				S.show("label", D + UP * 6, { tx = "FRRRRT!", c = PAPER, size = 1 })
			end },
			{ 0.75, function()
				if u.alive then
					S.hit(u, P, R, 2 * k, { knock = 4, fx = item.fx, bag = w })
				end
			end },
			{ 1.0, function()
				if u.alive then
					S.hit(u, P, R, 2 * k, { knock = 4, slow = 1, fx = item.fx, bag = w })
				end
			end },
			-- la buca trema: arriva il pacco (bersaglio bloccato)
			{ 1.2, function()
				st.flap = 0.3
				st.wob = 1
				S.say(slab, "SCRICCH...", BRASS, 0.5)
				S.warn(P, R, 0.65, c)
			end },
			{ 1.85, function()
				st.wob = 0
				st.flap = 1
				if not u.alive then
					return
				end
				local box = S.part({ size = Vector3.new(2.2, 1.8, 2.2), color = BOX, life = 1 })
				local tape = S.part({ size = Vector3.new(0.5, 1.85, 2.25), color = PAPER, life = 1 })
				S.fly(box, mouth, P + UP * 1.5, 0.15, 0.5, nil, 1)
				S.fly(tape, mouth, P + UP * 1.5, 0.15, 0.5, nil, 1)
				G.after(0.15, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 6, { tx = "PACCO!", c = BOX, size = 1.3 })
					S.show("props", P + UP * 2, { mode = "cube", c = PAPER, c2 = cR, n = 8, size = 0.5 })
					S.hit(u, P, R, 8 * k, { knock = 32, up = 10, stun = 0.5, fx = item.fx, bag = w })
					S.fade(box, 0.4)
					S.fade(tape, 0.4)
				end, "postino pacco")
			end },
			{ 2.3, function()
				S.anim(0.4, function(a)
					st.y = -7 * a
					st.flap = 1 - a
				end)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 then
				return
			end
			door(ps, item, w)
		end,
	}
end
