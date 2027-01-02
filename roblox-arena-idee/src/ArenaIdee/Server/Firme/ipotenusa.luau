-- TRIANGOLO RETTANGOLO (stella M, strike): attorno al nemico si disegna per terra un triangolo rettangolo
-- con l'angolino retto segnato (il cerchio e' l'avviso). Sui due cateti stanno distesi due quadrati di vetro
-- giallo che si ribaltano come botole e gli sbattono addosso: "3 x 3 = 9!", "4 x 4 = 16!". Poi il quadrato
-- grande sull'ipotenusa si alza in piedi, "9 + 16 = ...", e cala di schianto: "= 25! COME VOLEVASI DIMOSTRARE!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local YEL = Color3.fromRGB(250, 215, 60)
	local INK = Color3.fromRGB(40, 40, 60)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 3.7
			rec.expires = G.now() + 3.7
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			local k = S.mul(item)
			local s = 2 * math.clamp(item.size or 1, 0.8, 1.3)
			local cY = item.colors[1] or YEL
			local c = G.fxColor(item.fx, cY)
			local L = 3.5
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
				local fx = G.flatDir(G.pos(u), P)
				if fx.Magnitude < 0.1 then
					fx = dir
				end
				local fz = Vector3.new(-fx.Z, 0, fx.X)
				-- vertici: angolo retto in O, cateti 3s (lungo fx) e 4s (lungo fz); il baricentro cade sul nemico
				local O = P - fx * s - fz * (4 * s / 3)
				local V = { O, O + fx * 3 * s, O + fz * 4 * s }
				local sides = { { V[1], V[2], 3 }, { V[3], V[1], 4 }, { V[2], V[3], 5 } }
				for i = 1, 3 do
					local a, b = sides[i][1] + UP * 0.15, sides[i][2] + UP * 0.15
					S.part({ size = Vector3.new(0.3, 0.2, (b - a).Magnitude), color = INK, neon = true, transp = 0.1, life = L, cf = CFrame.lookAt((a + b) / 2, b) })
				end
				S.part({ size = Vector3.new(1.2, 0.2, 1.2), color = INK, life = L, cf = S.face(O + (fx + fz) * 0.6 + UP * 0.15, fx) })
				-- un quadrato per lato, disteso fuori dal triangolo; ruota sul lato come una botola
				local sq = {}
				for i = 1, 3 do
					local a, b, n = sides[i][1], sides[i][2], sides[i][3]
					local along = (b - a).Unit
					local out = Vector3.new(along.Z, 0, -along.X)
					if (P - a):Dot(out) > 0 then
						out = -out
					end
					local hinge = CFrame.fromMatrix((a + b) / 2 + UP * 0.3, out:Cross(UP), UP)
					local p = S.part({ size = Vector3.new(n * s, 0.4, n * s), color = cY, mat = "Glass", transp = 0.35, life = L })
					sq[i] = { p = p, hinge = hinge, n = n, ang = 0 }
					p.CFrame = hinge * CFrame.new(0, 0, -n * s / 2)
				end
				local function setAng(q, ang)
					q.ang = ang
					if q.p.Parent then
						q.p.CFrame = q.hinge * CFrame.Angles(ang, 0, 0) * CFrame.new(0, 0, -q.n * s / 2)
					end
				end
				S.say(P + UP * 8, "TRIANGOLO RETTANGOLO!", cY, 0.8)
				S.warn(P, 4.5, 0.8, c)
				local function flip(i, dmg, txt)
					local q = sq[i]
					S.anim(0.25, function(a)
						setAng(q, math.pi * S.ease.inOut(a))
					end, function()
						if not u.alive then
							return
						end
						S.show("label", P + UP * 6, { tx = txt, c = cY, size = 1 })
						S.hit(u, P, 4.5, dmg * k, { knock = 6, fx = item.fx, bag = rec })
						S.fx("thud", { pos = P, r = 2 })
					end)
				end
				S.seq({
					{ 0.55, function() flip(1, 4, "3 x 3 = 9!") end },
					{ 0.7, function() S.warn(P, 4.5, 0.65, c) end },
					{ 1.1, function() flip(2, 5, "4 x 4 = 16!") end },
					{ 1.4, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.say(P + UP * 9, "9 + 16 = ...", cY, 0.8)
						S.warn(P, 6, 0.9, c)
						S.anim(0.4, function(a)
							setAng(sq[3], math.pi * 0.5 * S.ease.back(a))
						end)
					end },
					{ 2.05, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.anim(0.2, function(a)
							setAng(sq[3], math.pi * (0.5 + 0.5 * a * a))
						end, function()
							if not u.alive then
								return
							end
							S.show("label", P + UP * 8, { tx = "= 25! COME VOLEVASI DIMOSTRARE!", c = c, size = 1.2 })
							S.hit(u, P, 6, 11 * k, { knock = 20, up = 6, stun = 0.8, fx = item.fx, bag = rec })
							S.shake(P, 0.5)
							S.show("confetti", P + UP * 4, { c = cY, n = 25 })
						end)
					end },
					{ 2.9, function()
						for i = 1, 3 do
							S.fade(sq[i].p, 0.4)
						end
					end },
				})
			end, "ipotenusa")
		end,
	}
end
