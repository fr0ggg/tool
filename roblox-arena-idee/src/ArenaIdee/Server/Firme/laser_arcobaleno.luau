-- LASER ARCOBALENO (stella R, beam): il raggio di tutti i colori (innocuo, solo luce) che confonde resta.
-- Al primo colpo e poi ogni tre il raggio si piega ad arco e diventa uno SCIVOLO ARCOBALENO: parte dal cielo
-- sopra di te e finisce ai piedi del nemico, una striscia di colore alla volta. In cima si siede una
-- nuvoletta paffuta con gli occhi: "WIII!", e si butta giu' per lo scivolo prendendo velocita' (il cerchio
-- in fondo e' l'avviso). Alla fine gli arriva addosso come un cuscinone, "PUF-BUMP!", tra i coriandoli.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RAINBOW = {
		Color3.fromRGB(255, 70, 70),
		Color3.fromRGB(255, 160, 50),
		Color3.fromRGB(255, 235, 70),
		Color3.fromRGB(90, 220, 90),
		Color3.fromRGB(70, 150, 255),
		Color3.fromRGB(170, 90, 255),
	}
	local NS = 5
	local CLOUD = Color3.fromRGB(250, 250, 255)

	local function slide(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 55)
		if not (e and u.root) then
			return
		end
		w.slideT = G.now() + 3
		local k = S.mul(item)
		local bag = { item = item }
		local c = G.fxColor(item.fx, RAINBOW[3])
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = d:Cross(UP)
		local A = G.pos(u) + d * 2 + UP * 10
		local B = P + UP * 0.8
		local C = (A + B) / 2 + UP * 7
		local function curve(t)
			local s = 1 - t
			return A * (s * s) + C * (2 * s * t) + B * (t * t)
		end
		local L = 3
		local segs = {}
		local function stripe(i)
			local off = side * ((i - 3.5) * 0.65)
			for j = 1, NS do
				local p0 = curve((j - 1) / NS) + off
				local p1 = curve(j / NS) + off
				local m = (p0 + p1) / 2
				local sp = S.part({ size = Vector3.new(0.68, 0.25, (p1 - p0).Magnitude + 0.15), cf = CFrame.lookAt(m, p1), color = RAINBOW[i], neon = true, life = L })
				segs[#segs + 1] = sp
			end
		end
		for i = 1, #RAINBOW do
			G.after((i - 1) * 0.08, function()
				stripe(i)
			end, "arcobaleno striscia")
		end
		local body = S.part({ shape = "Ball", size = Vector3.new(3.2, 2.4, 3.2), color = CLOUD, transp = 1, life = L })
		local puffL = S.part({ shape = "Ball", size = Vector3.new(2, 1.8, 2), color = CLOUD, transp = 1, life = L })
		local puffR = S.part({ shape = "Ball", size = Vector3.new(2, 1.8, 2), color = CLOUD, transp = 1, life = L })
		local eyes = {
			S.part({ shape = "Ball", size = Vector3.new(0.45, 0.6, 0.45), color = Color3.fromRGB(40, 40, 60), transp = 1, life = L }),
			S.part({ shape = "Ball", size = Vector3.new(0.45, 0.6, 0.45), color = Color3.fromRGB(40, 40, 60), transp = 1, life = L }),
		}
		local cloud = { body, puffL, puffR, eyes[1], eyes[2] }
		local st = { t = 0, on = false }
		S.loop(function(dt, tt)
			if st.stop or not body.Parent then
				return false
			end
			local p = curve(st.t) + UP * 1.6
			local q = curve(math.min(1, st.t + 0.02)) + UP * 1.6
			local fwd = Vector3.new(q.X - p.X, 0, q.Z - p.Z)
			if fwd.Magnitude < 0.01 then
				fwd = d
			end
			local cf = CFrame.lookAt(p, p + fwd.Unit)
			body.CFrame = cf
			puffL.CFrame = cf * CFrame.new(-1.5, -0.2, 0.2)
			puffR.CFrame = cf * CFrame.new(1.5, -0.2, 0.2)
			eyes[1].CFrame = cf * CFrame.new(-0.55, 0.3, -1.45)
			eyes[2].CFrame = cf * CFrame.new(0.55, 0.3, -1.45)
			for i = 1, #cloud do
				cloud[i].Transparency = st.on and ((i <= 3) and 0.1 or 0) or 1
			end
			return u.alive
		end, L)
		S.seq({
			{ 0.55, function()
				st.on = true
				S.show("sparkle", A + UP * 1.5, { c = CLOUD, n = 6 })
				S.say(A + UP * 4, "WIII!", RAINBOW[5], 0.6)
				S.warn(P, 4, 0.95, c)
			end },
			{ 0.85, function()
				S.anim(0.65, function(a)
					st.t = a * a
				end, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 5, { tx = "PUF-BUMP!", c = RAINBOW[6], size = 1.4 })
					S.show("confetti", P + UP * 2, { c = RAINBOW[1], c2 = RAINBOW[5], n = 20 })
					local _, list = S.hit(u, P, 4, 10 * k, { knock = 30, up = 10, fx = item.fx, bag = bag })
					for i = 1, #(list or {}) do
						S.status(list[i].u, "confuse", 1.5)
					end
					S.anim(0.3, function(a)
						body.Size = Vector3.new(3.2 + 2 * a, 2.4 - 1.2 * a, 3.2 + 2 * a)
					end)
				end)
			end },
			{ 1.9, function()
				st.stop = true
				for i = 1, #cloud do
					S.fade(cloud[i], 0.4)
				end
				for i = 1, #segs do
					S.fade(segs[i], 0.3 + (i % NS) * 0.06)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 or G.now() < (w.slideT or 0) then
				return
			end
			slide(ps, item, w)
		end,
	}
end
