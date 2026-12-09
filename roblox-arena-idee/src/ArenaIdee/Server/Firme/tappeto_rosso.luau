-- TAPPETO ROSSO (stella P, strike): srotoli il tappeto rosso a tutta velocita' e travolgi chi c'e' sopra,
-- come sempre. Poi resta steso fino al nemico e in fondo si alza il pannello delle foto con le stelline.
-- "BENVENUTA STAR!": e arrivano i GIORNALISTI. Da dietro il pannello spuntano i microfoni sulle aste
-- lunghe, coi pomponi colorati, e lo punzecchiano uno alla volta: "UNA DOMANDA!", "TOC!" (ogni volta il
-- cerchio avvisa). Poi tutti insieme, "DICHIARAZIONE!", e lo spingono via. Tu: "NIENTE COMMENTI!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(200, 25, 40)
	local GOLD = Color3.fromRGB(255, 200, 60)
	local POLE = Color3.fromRGB(60, 60, 70)
	local FOAM = { Color3.fromRGB(60, 120, 230), Color3.fromRGB(250, 210, 40), Color3.fromRGB(70, 190, 90), Color3.fromRGB(240, 120, 30) }
	local N = 10

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4.4
			rec.expires = G.now() + 4.4
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cR = item.colors[1] or RED
			local cG = item.colors[2] or GOLD
			local c = G.fxColor(item.fx, cG)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local O = S.ground(G.pos(u) + d * 2)
				local xP = math.max(4, (P - O).Magnitude)
				local Lc = xP + 4
				local seg = Lc / N
				local L = 4
				local carpet = {}
				for i = 1, N do
					local xi = (i - 0.5) * seg
					carpet[i] = S.part({ size = Vector3.new(3.2, 0.2, seg + 0.05), color = cR, mat = "Fabric", life = L, cf = S.face(O + d * xi + UP * 0.1, d) })
				end
				local wall = S.part({ size = Vector3.new(7, 5, 0.3), color = Color3.fromRGB(25, 20, 40), life = L })
				local trim = S.part({ size = Vector3.new(7.2, 0.4, 0.4), color = cG, mat = "Metal", life = L })
				-- i quattro microfoni: asta + pompon; ext = quanto sono allungati verso di lui
				local W = O + d * (Lc + 0.5)
				local offs = { { -2.6, 3.8 }, { 2.6, 3.4 }, { -1.2, 1.6 }, { 1.4, 4.6 } }
				local mics = {}
				for j = 1, 4 do
					mics[j] = {
						pole = S.part({ shape = "Cylinder", size = Vector3.new(1, 0.22, 0.22), color = POLE, mat = "Metal", transp = 1, life = L }),
						head = S.part({ shape = "Ball", size = Vector3.new(1.1, 1.1, 1.1), color = FOAM[j], mat = "Fabric", transp = 1, life = L }),
						from = W + d * 0.8 + side * offs[j][1] + UP * offs[j][2],
						to = P + side * offs[j][1] * 0.25 + UP * (2 + j * 0.3) + d * 0.6,
						ext = 0,
					}
				end
				local st = { rise = -5.5 }
				S.loop(function()
					if not wall.Parent then
						return false
					end
					local Wp = W + UP * (2.5 + st.rise)
					wall.CFrame = S.face(Wp, d)
					trim.CFrame = S.face(Wp + UP * 2.6, d)
					for j = 1, 4 do
						local m = mics[j]
						if m.ext > 0.02 then
							local tip = m.from:Lerp(m.to, m.ext)
							local len = math.max(0.3, (tip - m.from).Magnitude)
							m.pole.Size = Vector3.new(len, 0.22, 0.22)
							m.pole.CFrame = CFrame.lookAt((m.from + tip) / 2, tip) * CFrame.Angles(0, math.pi / 2, 0)
							m.head.CFrame = CFrame.new(tip)
							m.pole.Transparency = 0
							m.head.Transparency = 0
						else
							m.pole.Transparency = 1
							m.head.Transparency = 1
						end
					end
					return S.alive(rec)
				end, L)
				S.anim(0.4, function(a)
					st.rise = -5.5 * (1 - S.ease.back(a))
				end)
				S.say(wall, "BENVENUTA STAR!", cG, 0.9)
				S.show("sparkle", W + UP * 3, { c = cG, n = 10 })
				local function stab(j, ext, time)
					local m = mics[j]
					local from = m.ext
					S.anim(time, function(a)
						m.ext = from + (ext - from) * S.ease.out(a)
					end)
				end
				-- tre punzecchiate, una per microfono
				local asks = { { 0.6, "UNA DOMANDA!" }, { 1.15, "SOLO UNA!" }, { 1.7, "CHI LA VESTE?" } }
				for j = 1, 3 do
					local q = asks[j]
					G.after(q[1] - 0.1, function()
						if S.alive(rec) and u.alive then
							stab(j, 0.55, 0.3)
							S.warn(P, 3, 0.6, c)
						end
					end, "tappeto mic")
					G.after(q[1] + 0.5, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						stab(j, 1, 0.1)
						S.say(mics[j].head, q[2], FOAM[j], 0.6)
						S.show("label", P + UP * (5 + j * 0.5), { tx = "TOC!", c = FOAM[j], size = 0.8 + j * 0.1 })
						S.hit(u, P + d * 2, 3, 3 * k, { knock = 6, stun = 0.3, fx = item.fx, bag = rec })
						G.after(0.15, function()
							stab(j, 0.6, 0.2)
						end, "tappeto mic su")
					end, "tappeto toc")
				end
				G.after(2.0, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					stab(4, 0.6, 0.3)
					S.say(W + UP * 6, "DICHIARAZIONE!", cG, 0.7)
					S.warn(P, 4, 0.6, c)
				end, "tappeto tutti")
				G.after(2.6, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					for j = 1, 4 do
						stab(j, 1.1, 0.12)
					end
					S.show("label", P + UP * 7, { tx = "SPINTONE!", c = cR, size = 1.3 })
					S.show("confetti", P + UP * 3, { c = cG, c2 = cR, n = 10 })
					S.hit(u, P + d * 3, 4.5, 8 * k, { knock = 28, up = 10, fx = item.fx, bag = rec })
				end, "tappeto spinta")
				G.after(3.0, function()
					for j = 1, 4 do
						stab(j, 0, 0.35)
					end
					if u.alive then
						S.say(u.model, "NIENTE COMMENTI!", cG, 0.8)
					end
				end, "tappeto basta")
				G.after(3.5, function()
					S.fade(wall, 0.4)
					S.fade(trim, 0.4)
					for i = 1, N do
						S.fade(carpet[i], 0.4)
					end
				end, "tappeto fine")
			end, "tappeto_rosso")
		end,
	}
end
