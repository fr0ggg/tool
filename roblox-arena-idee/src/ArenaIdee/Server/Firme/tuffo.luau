-- TUFFO (stella R, strike): il tuffo a bomba che inonda chi ti sta attorno resta. In piu' davanti a te
-- compare una POZZANGHERA piccolissima e un tuffatore tondo con cuffia e pinne si mette sul bordo a braccia
-- alzate: "PRONTI... VIA!". Fa un salto e si tuffa di testa nella pozzanghera, "PLIC!", sparendo tutto come
-- se fosse profondissima. Una fila di bollicine corre per terra fino al nemico, sotto di lui si apre un'altra
-- pozzanghera (il cerchio e' l'avviso) e "SPLAAASH!": il tuffatore schizza fuori da li' con una colonna
-- d'acqua che sbalza in aria il nemico. "SORPRESA!", e giu' di nuovo: "PLOF!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WATER = Color3.fromRGB(80, 170, 240)
	local SUIT = Color3.fromRGB(240, 90, 70)
	local FIN = Color3.fromRGB(250, 210, 50)
	local SKIN = Color3.fromRGB(240, 200, 160)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.2
			rec.expires = G.now() + 4.2
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local k = S.mul(item)
				local cA = item.colors[1] or WATER
				local cW = item.colors[2] or Color3.fromRGB(245, 245, 245)
				local c = G.fxColor(item.fx, cA)
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local A = S.ground(G.pos(u) + d * 5)
				local L = 3.8
				local flat = CFrame.Angles(0, 0, math.pi / 2)
				local pud1 = S.part({ shape = "Cylinder", size = Vector3.new(0.12, 3, 3), color = cA, transp = 0.2, mat = "Glass", cf = CFrame.new(A + UP * 0.06) * flat, life = L })
				local pud2 = S.part({ shape = "Cylinder", size = Vector3.new(0.12, 0.3, 0.3), color = cA, transp = 0.2, mat = "Glass", cf = CFrame.new(P + UP * 0.06) * flat, life = L })
				local body = S.part({ shape = "Ball", size = Vector3.new(1.8, 2.2, 1.8), color = SUIT, life = L })
				local cap = S.part({ shape = "Ball", size = Vector3.new(1.3, 1.3, 1.3), color = cW, life = L })
				local parts = { body, cap }
				local offs = { CFrame.new(), CFrame.new(0, 1.3, 0) }
				for i = 1, 2 do
					local s = (i == 1) and 1 or -1
					parts[#parts + 1] = S.part({ size = Vector3.new(0.3, 1.3, 0.3), color = SKIN, life = L })
					offs[#offs + 1] = CFrame.new(s * 0.45, 1.9, 0) * CFrame.Angles(0, 0, -s * 0.25)
					parts[#parts + 1] = S.part({ size = Vector3.new(0.8, 0.2, 1.4), color = FIN, life = L })
					offs[#offs + 1] = CFrame.new(s * 0.4, -1.2, -0.4)
				end
				-- il tuffatore: pos = centro, pitch = rotazione di testa (0 in piedi, -pi a testa in giu')
				local st = { pos = A - d * 2.4 + UP * 1.3, pitch = 0 }
				S.loop(function(dt, t)
					if not body.Parent then
						return false
					end
					local D = CFrame.lookAt(st.pos, st.pos + d) * CFrame.Angles(st.pitch, 0, 0)
					for i = 1, #parts do
						parts[i].CFrame = D * offs[i]
					end
					return S.alive(rec)
				end, L)
				S.say(body, "PRONTI... VIA!", cW, 0.6)
				local ok0, mk = G.knock, G.motion
				G.knock = function(t, v, ...) if t == u then print("DBG KNOCK", G.now(), v) end return ok0(t, v, ...) end
				G.motion = function(t, m, ...) if t == u then print("DBG MOTION", G.now(), m) end return mk(t, m, ...) end
				local od = G.damage
				G.damage = function(a, t, ...) if t == u then print("DBG DMG from", a and a.item and a.item.id, a == u, G.now()) end return od(a, t, ...) end
				local function vanish(on)
					for i = 1, #parts do
						parts[i].Transparency = on and 1 or 0
					end
				end
				local bub = {}
				S.seq({
					{ 0.3, function()
						local from = st.pos
						S.anim(0.5, function(a)
							st.pos = from:Lerp(A + UP * 0.6, a) + UP * (5 * 4 * a * (1 - a))
							st.pitch = -math.pi * a
						end)
					end },
					{ 0.8, function()
						if not S.alive(rec) then
							return
						end
						S.show("label", A + UP * 3, { tx = "PLIC!", c = cA, size = 1 })
						S.show("ring", A + UP * 0.2, { c = cA, r = 3 })
						local from = st.pos
						S.anim(0.15, function(a)
							st.pos = from - UP * 3 * a
						end, function()
							vanish(true)
						end)
						-- la seconda pozzanghera si apre dove il nemico e' adesso (da qui la mira resta ferma)
						if e and e.alive then
							P = S.ground(G.pos(e))
							pud2.CFrame = CFrame.new(P + UP * 0.06) * flat
						end
						S.warn(P, 4, 0.7, c)
						S.anim(0.3, function(a)
							pud2.Size = Vector3.new(0.12, 0.3 + 3.7 * a, 0.3 + 3.7 * a)
						end)
						for i = 1, 5 do
							bub[i] = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = cW, transp = 0.3, mat = "Glass", life = 1 })
						end
						S.anim(0.55, function(a)
							for i = 1, 5 do
								local f = math.clamp(a * 1.3 - i * 0.06, 0, 1)
								if bub[i].Parent then
									bub[i].CFrame = CFrame.new(A:Lerp(P, f) + UP * (0.4 + math.abs(math.sin(f * 12 + i)) * 0.6))
								end
							end
						end)
					end },
					{ 1.5, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 7, { tx = "SPLAAASH!", c = cA, size = 1.4 })
						S.show("props", P + UP, { mode = "ball", c = cA, n = 10, size = 0.4 })
						S.fx("geyser", { c = cA, pos = P, r = 3 })
						S.hit(u, P, 4, 11 * k, { knock = 6, up = 40, fx = item.fx, bag = rec })
						local col = S.part({ shape = "Cylinder", size = Vector3.new(1, 3, 3), color = cA, transp = 0.35, mat = "Glass", life = 1.2 })
						S.anim(0.35, function(a)
							if col.Parent then
								col.Size = Vector3.new(10 * a + 0.5, 3, 3)
								col.CFrame = CFrame.new(P + UP * (5 * a)) * flat
							end
						end, function()
							S.fade(col, 0.5)
						end)
						st.pitch = 0
						st.pos = P - UP * 2
						vanish(false)
						S.anim(0.4, function(a)
							st.pos = P + UP * (-2 + 10 * S.ease.out(a))
						end)
					end },
					{ 1.95, function()
						S.say(body, "SORPRESA!", cW, 0.7)
						S.show("confetti", body.Position, { c = cA, c2 = cW, n = 8 })
					end },
					{ 2.4, function()
						local from = st.pos
						S.anim(0.4, function(a)
							st.pos = from:Lerp(P - UP * 3, a * a)
							st.pitch = -math.pi * a
						end, function()
							vanish(true)
							S.show("label", P + UP * 3, { tx = "PLOF!", c = cA, size = 0.9 })
						end)
					end },
					{ 2.9, function()
						S.fade(pud1, 0.4)
						S.fade(pud2, 0.4)
					end },
				})
			end, "tuffo")
		end,
	}
end
