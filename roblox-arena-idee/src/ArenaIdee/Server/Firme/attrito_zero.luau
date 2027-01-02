-- ATTRITO ZERO (stella O, trap): le pozze dove si scivola per sempre restano. In piu' sotto il nemico si
-- stende una pista lucidissima da problema di fisica, "IPOTESI: ATTRITO ZERO", con una grossa molla a ogni
-- capo. Uno sbuffo d'aria, "FFFT!", lo spinge (il cerchio e' l'avviso) e lui non si ferma piu': arriva alla
-- molla, "BOING!", torna indietro dritto sull'altra, "BOING!", e l'ultima lo sbalza fuori: "NON SI FERMA PIU'!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ICE = Color3.fromRGB(170, 230, 255)
	local WHITE = Color3.fromRGB(250, 250, 255)
	local RED = Color3.fromRGB(230, 70, 60)
	local STEEL = Color3.fromRGB(170, 175, 185)
	local SP = 6.5 -- distanza delle molle dal centro

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 3.8
			rec.expires = G.now() + 3.8
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cI = item.colors[1] or ICE
			local cW = item.colors[2] or WHITE
			local c = G.fxColor(item.fx, Color3.fromRGB(120, 200, 255))
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 60)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local L = 3.3
				local lane = S.part({ size = Vector3.new(0.1, 0.12, 5), color = cI, mat = "Glass", transp = 0.25, life = L })
				local shine = S.part({ size = Vector3.new(0.4, 0.14, 4.6), color = cW, neon = true, transp = 0.3, life = L })
				-- molle: piastra di fondo, tre spire, cuscinetto rosso davanti
				local springs = {}
				for j = 1, 2 do
					local s = (j == 1) and 1 or -1
					local sp = { s = s, comp = 0, back = S.part({ size = Vector3.new(0.5, 3, 3), color = STEEL, mat = "Metal", life = L }) }
					sp.pad = S.part({ size = Vector3.new(0.5, 2.6, 2.6), color = RED, life = L })
					sp.coils = {}
					for i = 1, 3 do
						sp.coils[i] = S.part({ shape = "Cylinder", size = Vector3.new(0.25, 2, 2), color = STEEL, mat = "Metal", life = L })
					end
					springs[j] = sp
				end
				local st = { w = 0 }
				S.loop(function(dt, t)
					if not lane.Parent then
						return false
					end
					local len = 2 * SP + 1
					lane.Size = Vector3.new(math.max(0.1, len * st.w), 0.12, 5)
					lane.CFrame = CFrame.fromMatrix(P + UP * 0.06, side, UP)
					local sx = (math.fmod(t * 0.8, 1) - 0.5) * len * st.w
					shine.CFrame = CFrame.fromMatrix(P + side * sx + UP * 0.08, side, UP) * CFrame.Angles(0, 0.5, 0)
					for j = 1, 2 do
						local sp = springs[j]
						local o = side * sp.s
						local base = P + o * (SP + 1.2) * math.max(0.05, st.w) + UP * 1.6
						sp.back.CFrame = CFrame.fromMatrix(base, o, UP)
						local reach = 2.2 * (1 - sp.comp) + 0.4
						for i = 1, 3 do
							sp.coils[i].CFrame = CFrame.fromMatrix(base - o * (reach * i / 4), o, UP)
						end
						sp.pad.CFrame = CFrame.fromMatrix(base - o * (reach + 0.2), o, UP)
					end
					return S.alive(rec)
				end, L)
				S.anim(0.35, function(a)
					st.w = S.ease.out(a)
				end)
				S.show("label", P + UP * 7, { tx = "IPOTESI: ATTRITO ZERO", c = cI, size = 0.9 })
				S.warn(P, 3.5, 0.85, c)
				-- una molla: si carica (avviso dalla sua parte), poi scatta e rispedisce indietro
				local function boing(j, t0, dmg, knock, up, word)
					local sp = springs[j]
					local at = P + side * sp.s * SP
					G.after(t0 - 0.75, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.warn(P + side * sp.s * (SP - 2), 4.2, 0.75, c)
						S.anim(0.6, function(a)
							sp.comp = 0.75 * a
						end)
					end, "attrito carica")
					G.after(t0, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.anim(0.25, function(a)
							sp.comp = 0.75 * (1 - S.ease.elastic(a))
						end)
						S.show("label", at + UP * 5, { tx = word, c = RED, size = 1.1 })
						S.hit(u, at, SP, dmg * k, { knock = knock, up = up, fx = item.fx, bag = rec })
					end, "attrito boing")
				end
				S.seq({
					{ 0.45, function()
						S.show("smoke", P - side * 2.5 + UP * 2, { c = cW, n = 4 })
						S.say(P - side * 3 + UP * 3, "FFFT!", cW, 0.5)
					end },
					{ 0.9, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.hit(u, P - side * 3, 6, 3 * k, { knock = 18, fx = item.fx, bag = rec })
						S.say(P + UP * 5, "NON MI FERMO!", cI, 0.6)
					end },
				})
				boing(1, 1.65, 5, 22, nil, "BOING!")
				boing(2, 2.45, 6, 26, 10, "BOING!")
				G.after(2.65, function()
					S.show("label", P + UP * 8, { tx = "NON SI FERMA PIU'!", c = c, size = 1.1 })
				end, "attrito fine")
				G.after(2.95, function()
					S.fade(lane, 0.3)
					S.fade(shine, 0.3)
					for j = 1, 2 do
						S.fade(springs[j].back, 0.3)
						S.fade(springs[j].pad, 0.3)
						for i = 1, 3 do
							S.fade(springs[j].coils[i], 0.3)
						end
					end
				end, "attrito via")
			end, "attrito_zero")
		end,
	}
end
