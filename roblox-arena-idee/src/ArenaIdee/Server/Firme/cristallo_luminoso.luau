-- CRISTALLO LUMINOSO (stella S, build): il grappolo di cristalli che spara raggi di luce resta. In piu' di lato
-- spunta un cristallo azzurro e tra lui e il nemico si pianta una LASTRA DI VETRO. Il primo raggio parte dritto
-- ma attraversando il vetro si piega e va a vuoto: "OPS! LA LUCE SI PIEGA!". Il cristallo si gira un pochino,
-- "CORREGGO LA MIRA..." (il cerchio e' l'avviso), e il secondo raggio entra storto, si piega e arriva preciso:
-- "CENTRO!". Poi la lastra sprofonda, "E SENZA VETRO?", e il terzo raggio va dritto dritto: "DRITTO DRITTO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLUE = Color3.fromRGB(60, 160, 255)
	local CYAN = Color3.fromRGB(0, 230, 255)
	local GLASS = Color3.fromRGB(210, 235, 245)
	local ROCK = Color3.fromRGB(95, 90, 100)
	local BEAM_H = 3

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4
			rec.expires = G.now() + 4
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive and u.root) then
					return
				end
				local k = S.mul(item)
				local cB = item.colors[1] or BLUE
				local cC = item.colors[2] or CYAN
				local c = G.fxColor(item.fx, cC)
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				local side = Vector3.new(-d.Z, 0, d.X)
				local C = P - d * 9 + side * 5
				local n = G.flatDir(C, P)
				local nside = Vector3.new(-n.Z, 0, n.X)
				local M = C:Lerp(P, 0.5) + UP * BEAM_H
				local L = 3.6
				local rock = S.part({ shape = "Cylinder", size = Vector3.new(1, 3, 3), color = ROCK, mat = "Slate", life = L })
				local gems = {}
				for i = 1, 3 do
					local h = 4.2 - i * 0.9
					gems[i] = S.part({ size = Vector3.new(0.9, h, 0.9), color = (i == 1) and cB or cC, neon = true, transp = 0.15, life = L })
				end
				local slab = S.part({ size = Vector3.new(6, 5, 0.5), color = GLASS, mat = "Glass", transp = 0.45, life = L })
				local beams = {}
				for i = 1, 5 do
					beams[i] = S.part({ size = Vector3.new(0.35, 0.35, 1), color = cC, neon = true, transp = 1, life = L })
				end
				-- y = crescita, turn = rotazione del cristallo, slabY = lastra che sale
				local st = { y = 0, turn = 0, slabY = 0 }
				S.loop(function(dt, t)
					if not rock.Parent then
						return false
					end
					local g = S.ground(C)
					rock.CFrame = CFrame.new(g + UP * 0.5 * st.y) * CFrame.Angles(0, 0, math.pi / 2)
					local base = CFrame.lookAt(g, g + n) * CFrame.Angles(0, st.turn, 0)
					for i = 1, 3 do
						local h = 4.2 - i * 0.9
						local off = (i == 1) and Vector3.new(0, 0, 0) or Vector3.new((i == 2) and 0.8 or -0.8, 0, 0.3)
						local tilt = (i == 1) and 0 or ((i == 2) and -0.35 or 0.35)
						gems[i].CFrame = base * CFrame.new(off) * CFrame.Angles(0, 0, tilt) * CFrame.new(0, (h / 2) * st.y + 0.6, 0) * CFrame.Angles(0, math.pi / 4 + t * 0.6, 0)
					end
					local sm = M + UP * (-5 * (1 - st.slabY))
					slab.CFrame = CFrame.lookAt(sm, sm + n)
					return S.alive(rec)
				end, L)
				local function seg(p, a, b)
					local len = math.max(0.2, (b - a).Magnitude)
					p.Size = Vector3.new(0.35, 0.35, len)
					p.CFrame = CFrame.lookAt((a + b) / 2, b)
					p.Transparency = 0.05
					G.after(0.45, function()
						if p.Parent then
							S.fade(p, 0.2)
						end
					end, "cristallo raggio")
				end
				local S0 = S.ground(C) + UP * BEAM_H
				S.anim(0.3, function(a)
					st.y = S.ease.back(a)
					st.slabY = S.ease.out(a)
				end)
				S.say(S0 + UP * 3, "BRILLO!", cC, 0.5)
				S.seq({
					{ 0.45, function()
						-- primo raggio: dritto fino al vetro, poi piegato di lato: a vuoto
						local bend = (n * math.cos(0.5) + nside * math.sin(0.5)).Unit
						seg(beams[1], S0, M)
						seg(beams[2], M, M + bend * 12)
						S.say(M + UP * 4, "OPS! LA LUCE SI PIEGA!", cC, 0.8)
					end },
					{ 1.0, function()
						S.say(S0 + UP * 3, "CORREGGO LA MIRA...", cB, 0.7)
						S.warn(P, 3, 0.75, c)
						S.anim(0.4, function(a)
							st.turn = 0.35 * S.ease.inOut(a)
						end)
					end },
					{ 1.75, function()
						local Mb = M - nside * 2.2
						seg(beams[3], S0, Mb)
						seg(beams[4], Mb, P + UP * BEAM_H)
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 6, { tx = "CENTRO!", c = cC, size = 1.2 })
						S.flash(P + UP * 2, cC, 6)
						S.hit(u, P, 3, 8 * k, { knock = 5, stun = 0.6, fx = item.fx, bag = rec })
						S.warn(P, 3, 0.6, c)
					end },
					{ 2.0, function()
						S.say(S0 + UP * 3, "E SENZA VETRO?", cB, 0.6)
						S.anim(0.3, function(a)
							st.slabY = 1 - a
							st.turn = 0.35 * (1 - a)
						end)
					end },
					{ 2.4, function()
						seg(beams[5], S0, P + UP * BEAM_H)
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 7, { tx = "DRITTO DRITTO!", c = cB, size = 1 })
						S.show("sparkle", P + UP * 3, { c = cC, n = 8 })
						S.hit(u, P, 3, 4 * k, { knock = 16, up = 8, fx = item.fx, bag = rec })
					end },
					{ 2.9, function()
						S.fade(rock, 0.4)
						for i = 1, 3 do
							S.fade(gems[i], 0.4)
						end
					end },
				})
			end, "cristallo_luminoso")
		end,
	}
end
