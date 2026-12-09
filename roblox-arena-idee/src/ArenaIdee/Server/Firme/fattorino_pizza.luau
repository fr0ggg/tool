-- FATTORINO DELLA PIZZA (stella Q, mount): lo scooter delle consegne sfreccia con la sua scia bollente come
-- sempre. Ogni tanto inchioda accanto al nemico: "CONSEGNA A DOMICILIO!", il bauletto si apre e sei cartoni
-- della pizza volano fuori uno dopo l'altro impilandosi accanto a lui in una TORRE altissima. La torre
-- traballa (la striscia per terra e' l'avviso): "OPS... OPS..." e gli crolla addosso: "CONSEGNATA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BOX = Color3.fromRGB(235, 225, 200)
	local RED = Color3.fromRGB(215, 50, 40)
	local N = 6
	local BH = 0.9

	local function tower(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and me.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cR = item.colors[1] or RED
		local c = G.fxColor(item.fx, Color3.fromRGB(255, 140, 40))
		S.hold(me, 3.3)
		local P = S.ground(G.pos(t))
		local d = G.flatDir(me.pos, P)
		if d.Magnitude < 0.1 then
			d = me.facing or Vector3.new(0, 0, -1)
		end
		me.facing = d
		local side = Vector3.new(-d.Z, 0, d.X)
		local B = P - side * 2.2
		local L = 3.3
		local trunk = S.part({ size = Vector3.new(1.8, 1.4, 1.8), color = cR, life = L })
		local lid = S.part({ size = Vector3.new(1.9, 0.25, 1.9), color = cR, life = L })
		local boxes = {}
		for i = 1, N do
			boxes[i] = S.part({ size = Vector3.new(3.2, BH * 0.85, 3.2), color = BOX, mat = "Cardboard", life = L })
		end
		local st = { lid = 0, tilt = 0, wob = 0, f = {} }
		for i = 1, N do
			st.f[i] = 0
		end
		S.loop(function(dt, tt)
			if not (trunk.Parent and model.Parent) then
				return false
			end
			local back = S.face(me.pos + UP * 2.6 - d * 1.6, d)
			trunk.CFrame = back
			lid.CFrame = back * CFrame.new(0, 0.7, 0.9) * CFrame.Angles(st.lid, 0, 0) * CFrame.new(0, 0.1, -0.9)
			local F = CFrame.fromMatrix(B, side, UP) * CFrame.Angles(0, 0, -(st.tilt + math.sin(tt * 14) * st.wob))
			for i = 1, N do
				local slot = F * CFrame.new(0, BH * (i - 0.5), 0) * CFrame.Angles(0, (i % 2) * 0.12, 0)
				local f = st.f[i]
				if f >= 1 then
					boxes[i].CFrame = slot
				else
					local from = back.Position + UP * 0.8
					local p = from:Lerp(slot.Position, f) + UP * math.sin(f * math.pi) * 5
					boxes[i].CFrame = CFrame.new(p) * CFrame.Angles(0, f * 6, 0)
				end
			end
			return tt < L - 0.05
		end, L)
		S.say(model, "CONSEGNA A DOMICILIO!", cR, 0.8)
		S.anim(0.25, function(a)
			st.lid = -1.6 * a
		end)
		-- i cartoni volano fuori e si impilano
		for i = 1, N do
			G.after(0.2 + i * 0.16, function()
				S.anim(0.3, function(a)
					st.f[i] = a
				end, function()
					st.f[i] = 1
					if i == N then
						S.show("label", B + UP * (BH * N + 2), { tx = "SEI PIZZE!", c = cR, size = 1 })
					end
				end)
			end, "fattorino cartone")
		end
		local tip = B + side * (BH * N + 0.6)
		G.after(1.35, function()
			if not (S.alive(rec) and me.alive) then
				return
			end
			S.say(B + UP * (BH * N + 1), "OPS... OPS...", BOX, 0.8)
			st.wob = 0.08
			S.part({ size = Vector3.new(3, 0.12, BH * N), cf = CFrame.lookAt((B + tip) / 2 + UP * 0.1, tip + UP * 0.1), color = c, neon = true, transp = 0.5, life = 1 })
			S.warn(P, 3.6, 1.0, c)
			S.anim(0.25, function(a)
				st.lid = -1.6 * (1 - a)
			end)
		end, "fattorino traballa")
		G.after(2.05, function()
			st.wob = 0
			if not (S.alive(rec) and me.alive) then
				return
			end
			S.anim(0.35, function(a)
				st.tilt = 1.5 * a * a
			end, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				S.show("label", P + UP * 6, { tx = "CONSEGNATA!", c = cR, size = 1.3 })
				S.show("smoke", P + UP, { c = Color3.fromRGB(255, 240, 220), n = 6 })
				S.shake(P, 0.4)
				S.line(me, B, tip, 2.6, 10 * k, { knock = 16, up = 8, stun = 0.6, fx = item.fx, bag = rec })
			end)
		end, "fattorino crollo")
		G.after(2.85, function()
			for i = 1, N do
				S.fade(boxes[i], 0.35)
			end
			S.fade(trunk, 0.35)
			S.fade(lid, 0.35)
		end, "fattorino via")
		return true
	end

	return {
		onUnit = function(u, rec)
			if not u.model then
				return
			end
			u.special = {
				every = 7,
				range = 22,
				pause = 3.3,
				next = G.now() + 0.3,
				fn = function(me, t)
					return tower(me, t, rec)
				end,
			}
		end,
	}
end
