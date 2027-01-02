-- GUIDA TASCABILE (stella R, throw): la guida che vola da sola dritta sul nemico resta. Al primo lancio e poi
-- ogni quarto la guidina si ferma a mezz'aria accanto a lui, si apre e legge il CONSIGLIO DEL GIORNO:
-- "ATTENZIONE: CADUTA SASSI!". Accanto al nemico spunta dal terreno il cartello stradale a triangolo e il
-- consiglio si avvera: dal cielo piovono sassolini uno dopo l'altro (ognuno col suo cerchio), "TOC! TOC!",
-- e per ultimo uno bello grosso, "TONF!". La guida si richiude soddisfatta: "C'ERA SCRITTO A PAGINA TRE!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local YEL = Color3.fromRGB(250, 205, 40)
	local BLUE = Color3.fromRGB(40, 90, 190)
	local PAPER = Color3.fromRGB(250, 245, 225)
	local RED = Color3.fromRGB(215, 40, 40)
	local ROCK = Color3.fromRGB(140, 130, 120)
	local OFF = { { 1.4, 0.6 }, { -1.2, 1.1 }, { 0.3, -1.5 }, { 0, 0 } }

	local function tip(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and S.enemy(u, 45)
		if not (e and u.root) then
			return
		end
		w.guidaT = G.now() + 3
		local k = S.mul(item)
		local bag = { item = item }
		local cY = item.colors[1] or YEL
		local cB = item.colors[2] or BLUE
		local c = G.fxColor(item.fx, cY)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, 1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local rot = CFrame.lookAt(Vector3.new(0, 0, 0), -d)
		local L = 3
		local covers = {
			S.part({ size = Vector3.new(1.5, 2.1, 0.15), color = cY, life = L }),
			S.part({ size = Vector3.new(1.5, 2.1, 0.15), color = cB, life = L }),
		}
		local pages = S.part({ size = Vector3.new(2.6, 1.9, 0.1), color = PAPER, transp = 1, life = L })
		-- il cartello: palo, triangolo rosso e triangolo bianco davanti
		local S0 = P + side * 3.2 - d * 1
		local pole = S.part({ shape = "Cylinder", size = Vector3.new(4, 0.3, 0.3), color = Color3.fromRGB(170, 170, 180), mat = "Metal", life = L })
		local tri = {
			S.part({ shape = "Wedge", size = Vector3.new(0.15, 3, 1.7), color = RED, life = L }),
			S.part({ shape = "Wedge", size = Vector3.new(0.15, 3, 1.7), color = RED, life = L }),
			S.part({ shape = "Wedge", size = Vector3.new(0.12, 2.1, 1.15), color = PAPER, life = L }),
			S.part({ shape = "Wedge", size = Vector3.new(0.12, 2.1, 1.15), color = PAPER, life = L }),
		}
		local st = { b = G.pos(u) + UP * 2, o = 0, sign = -5 }
		S.loop(function(dt, t)
			if not pages.Parent then
				return false
			end
			local bc = CFrame.new(st.b) * rot
			for i = 1, 2 do
				local sg = (i == 1) and -1 or 1
				covers[i].CFrame = bc * CFrame.Angles(0, sg * (1 - st.o) * 1.45, 0) * CFrame.new(sg * 0.75, 0, 0)
			end
			pages.CFrame = bc * CFrame.new(0, 0, 0.1)
			pages.Transparency = 1 - st.o
			local sc = CFrame.lookAt(S0, S0 - d) * CFrame.new(0, st.sign, 0)
			pole.CFrame = sc * CFrame.new(0, 2, 0) * CFrame.Angles(0, 0, math.pi / 2)
			local top = sc * CFrame.new(0, 5, 0)
			tri[1].CFrame = top * CFrame.new(-0.85, 0, 0) * CFrame.Angles(0, math.pi / 2, 0)
			tri[2].CFrame = top * CFrame.new(0.85, 0, 0) * CFrame.Angles(0, -math.pi / 2, 0)
			tri[3].CFrame = top * CFrame.new(-0.58, -0.25, -0.1) * CFrame.Angles(0, math.pi / 2, 0)
			tri[4].CFrame = top * CFrame.new(0.58, -0.25, -0.1) * CFrame.Angles(0, -math.pi / 2, 0)
			return true
		end, L)
		local b0 = st.b
		S.anim(0.4, function(a)
			st.b = b0:Lerp(P - d * 3 - side * 2.5 + UP * 5, a) + UP * 3 * math.sin(a * math.pi)
		end, function()
			S.anim(0.2, function(a)
				st.o = S.ease.back(a)
			end)
			S.say(st.b + UP * 2, "CONSIGLIO DEL GIORNO...", cY, 0.6)
		end)
		S.seq({
			{ 0.7, function()
				S.anim(0.25, function(a)
					st.sign = -5 + 5 * S.ease.back(a)
				end)
				S.show("label", S0 + UP * 8, { tx = "ATTENZIONE: CADUTA SASSI!", c = RED, size = 0.9 })
				S.warn(P, 3, 1.5, c)
			end },
		})
		for i = 1, 4 do
			local big = (i == 4)
			local spot = P + side * OFF[i][1] + d * OFF[i][2]
			G.after(1.0 + (i - 1) * 0.3, function()
				local r = big and 1.6 or 0.6
				local rock = S.part({ shape = "Ball", size = Vector3.new(r * 2, r * 1.7, r * 2), color = ROCK, mat = "Slate", life = 1 })
				S.fly(rock, spot + UP * 16, spot + UP * r, 0.3, 0, function()
					S.fade(rock, 0.4)
					if not u.alive then
						return
					end
					S.show("label", spot + UP * (big and 6 or 3.5), { tx = big and "TONF!" or "TOC!", c = big and RED or ROCK, size = big and 1.3 or 0.7 })
					S.fx("thud", { pos = spot, r = big and 3 or 1.5 })
					S.hit(u, spot, big and 3 or 2, (big and 6 or 3) * k, { knock = big and 10 or 2, stun = big and 0.5 or nil, fx = item.fx, bag = bag })
				end)
			end, "guida sasso")
		end
		S.seq({
			{ 2.3, function()
				S.anim(0.12, function(a)
					st.o = 1 - a
				end)
				S.say(st.b + UP * 1, "C'ERA SCRITTO A PAGINA TRE!", cY, 0.7)
			end },
			{ 2.6, function()
				for _, p in ipairs({ covers[1], covers[2], pages, pole, tri[1], tri[2], tri[3], tri[4] }) do
					S.fade(p, 0.3)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.guidaT or 0) then
				return
			end
			tip(ps, item, w)
		end,
	}
end
