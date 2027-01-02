-- TUBO ROTTO (stella T, strike): il getto che esplode dal pavimento resta. In piu' da te fino al nemico spunta un
-- lungo tubo grigio con un manometro in fondo, tappato da un turacciolo proprio sotto di lui. "GLU... GLU...":
-- dentro al tubo corre un bozzo d'acqua che lo gonfia al suo passaggio, arriva in fondo e "PSST!", il tappo
-- schizza via. Il manometro va sul rosso, "PRESSIONE!", e arriva un bozzo enorme (il cerchio e' l'avviso):
-- "SPRUUUZ!", una fontana che lo spara in alto. Poi il tubo si sgonfia sbuffando: "RIPARATO... PIU' O MENO".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WATER = Color3.fromRGB(80, 170, 255)
	local PIPE = Color3.fromRGB(140, 145, 150)
	local CORK = Color3.fromRGB(190, 140, 90)
	local RED = Color3.fromRGB(230, 50, 40)
	local N = 7

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.2
			rec.expires = G.now() + 4.2
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local k = S.mul(item)
				local cW = item.colors[1] or WATER
				local cP = item.colors[2] or PIPE
				local c = G.fxColor(item.fx, cW)
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local A = S.ground(G.pos(u))
				local d = G.flatDir(A, P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				A = A + d * 3
				local L = 3.6
				-- il percorso del tubo: un po' a serpentina da A a P
				local pts = {}
				for i = 0, N do
					local s = i / N
					pts[i] = A:Lerp(P, s) + side * math.sin(s * math.pi * 2) * 1.5 * (1 - s) + UP * 0.6
				end
				local segs = {}
				for i = 1, N do
					segs[i] = S.part({ shape = "Cylinder", size = Vector3.new(1, 1, 1), color = cP, mat = "Metal", life = L })
				end
				local elbow = S.part({ shape = "Cylinder", size = Vector3.new(1.4, 1.1, 1.1), cf = CFrame.new(P + UP * 1.2) * CFrame.Angles(0, 0, math.pi / 2), color = cP, mat = "Metal", life = L })
				local cork = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 0.8, 0.8), cf = CFrame.new(P + UP * 2.1) * CFrame.Angles(0, 0, math.pi / 2), color = CORK, life = L })
				local gauge = S.part({ shape = "Cylinder", size = Vector3.new(0.3, 1.6, 1.6), color = Color3.fromRGB(245, 245, 245), life = L })
				local needle = S.part({ size = Vector3.new(0.1, 0.7, 0.1), color = RED, neon = true, life = L })
				-- b = dove sta il bozzo (0..1, fuori se < 0), big = quanto e' grosso, g = lancetta del manometro
				local st = { b = -1, big = 0.6, g = 0, gone = false }
				local GP = A + UP * 2.4
				S.loop(function(dt, tt)
					if st.gone or not segs[1].Parent then
						return false
					end
					for i = 1, N do
						local a, b = pts[i - 1], pts[i]
						local s = (i - 0.5) / N
						local x = (s - st.b) / 0.12
						local fat = 0.9 + st.big * math.exp(-x * x)
						local len = (b - a).Magnitude
						segs[i].Size = Vector3.new(len + 0.3, fat, fat)
						segs[i].CFrame = CFrame.lookAt((a + b) / 2, b) * CFrame.Angles(0, math.pi / 2, 0)
					end
					local gc = S.face(GP, -d) * CFrame.Angles(0, math.pi / 2, 0)
					gauge.CFrame = gc
					local an = -1.2 + 2.4 * st.g + math.sin(tt * 30) * 0.1 * st.g
					needle.CFrame = S.face(GP, -d) * CFrame.new(0, 0, -0.2) * CFrame.Angles(0, 0, -an) * CFrame.new(0, 0.3, 0)
					return true
				end, L)
				S.say(GP + UP * 1.5, "GLU... GLU...", cW, 0.8)
				S.anim(0.95, function(a)
					st.b = a * 1.05
					st.g = a * 0.4
				end)
				S.warn(P, 3.2, 0.95, c)
				local lk = { Q = P }
				S.seq({
					{ 0.95, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st.b = -1
						S.show("label", P + UP * 6, { tx = "PSST!", c = cW, size = 1 })
						S.fly(cork, P + UP * 2.1, P + d * 3 + UP * 0.5, 0.6, 6)
						S.fx("geyser", { c = cW, pos = P, r = 2 })
						S.hit(u, P, 3.2, 5 * k, { knock = 6, slow = 1, fx = item.fx, bag = rec })
					end },
					{ 1.3, function()
						S.say(GP + UP * 1.5, "PRESSIONE!", RED, 0.7)
						st.big = 1.6
						S.anim(0.9, function(a)
							st.b = a * 1.05
							st.g = 0.4 + 0.6 * a
						end)
						lk.Q = P
						S.warn(P, 3.6, 0.95, c)
					end },
					{ 2.25, function()
						st.b = -1
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 9, { tx = "SPRUUUZ!", c = cW, size = 1.4 })
						S.fx("geyser", { c = cW, pos = P, r = 4 })
						S.show("props", P + UP * 3, { mode = "ball", c = cW, n = 12, size = 0.3 })
						S.hit(u, lk.Q, 3.6, 8 * k, { knock = 8, up = 30, fx = item.fx, bag = rec })
					end },
					{ 2.6, function()
						S.say(GP + UP * 1.5, "RIPARATO... PIU' O MENO", cP, 0.8)
						st.big = 0
						S.anim(0.4, function(a)
							st.g = 1 - a
						end)
					end },
					{ 3.1, function()
						st.gone = true
						for i = 1, N do
							S.fade(segs[i], 0.4)
						end
						S.fade(elbow, 0.4)
						S.fade(cork, 0.4)
						S.fade(gauge, 0.4)
						S.fade(needle, 0.4)
					end },
				})
			end, "tubo rotto")
		end,
	}
end
