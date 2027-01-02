-- CANCELLINO DELLA LAVAGNA (stella M, throw): il cancellino lanciato che fa una nuvola di gesso resta. In
-- piu' attorno al nemico compare uno scarabocchio di gesso a stella, e dall'alto scende un cancellino gigante
-- che lo cancella riga per riga, avanti e indietro, "SFREGA! SFREGA!" (il cerchio e' l'avviso). Finito,
-- "PULITO!": si alza, fa una capriola e gli piomba addosso piatto, "TUM!", in un nuvolone bianco.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(205, 170, 120)
	local FELT = Color3.fromRGB(110, 110, 120)
	local CHALK = Color3.fromRGB(245, 245, 240)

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
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cF = item.colors[1] or FELT
			local cW = item.colors[2] or WOOD
			local c = G.fxColor(item.fx, CHALK)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or (spot + dir * 12))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local L = 3.9
				local strokes = {}
				for i = 1, 3 do
					strokes[i] = S.part({ size = Vector3.new(0.5, 0.06, 6.5), cf = S.face(P + UP * 0.1, d) * CFrame.Angles(0, (i - 2) * 1.05, 0), color = CHALK, neon = true, life = L })
				end
				local top = S.part({ size = Vector3.new(1.8, 0.8, 3.6), color = cW, mat = "Wood", life = L })
				local felt = S.part({ size = Vector3.new(1.8, 0.6, 3.6), color = cF, mat = "Fabric", life = L })
				local st = { x = -5, y = 16, flip = 0 }
				S.loop(function()
					if not top.Parent then
						return false
					end
					local cf = S.face(P + side * st.x + UP * st.y, d) * CFrame.Angles(0, 0, st.flip)
					felt.CFrame = cf * CFrame.new(0, 0.3, 0)
					top.CFrame = cf * CFrame.new(0, 1, 0)
					return S.alive(rec)
				end, L)
				S.say(P + UP * 8, "CHE SCARABOCCHIO!", c, 0.8)
				S.warn(P, 3.6, 0.8, c)
				S.anim(0.5, function(a)
					st.y = 16 - 16 * S.ease.out(a)
				end)
				local function scrub(i, from, to)
					if not (S.alive(rec) and u.alive) then
						return
					end
					local hit = false
					S.anim(0.35, function(a)
						st.x = from + (to - from) * a
						if not hit and a >= 0.5 then
							hit = true
							S.show("smoke", P + UP, { c = CHALK, n = 6, r = 3 })
							S.hit(u, P, 3.6, 2 * k, { knock = 6, slow = 1, fx = item.fx, bag = rec })
							S.fade(strokes[i], 0.25)
						end
					end)
					S.show("label", P + UP * (6 + i * 0.6), { tx = "SFREGA!", c = cF, size = 0.9 })
				end
				S.seq({
					{ 0.8, function()
						scrub(1, -5, 5)
						S.warn(P, 3.6, 0.8, c)
					end },
					{ 1.2, function()
						scrub(2, 5, -5)
					end },
					{ 1.6, function()
						scrub(3, -5, 0)
					end },
					{ 2.0, function()
						if not S.alive(rec) then
							return
						end
						S.say(P + UP * 9, "PULITO!", c, 0.7)
						S.warn(P, 4, 0.75, c)
						S.anim(0.6, function(a)
							st.y = 10 * math.sin(a * math.pi * 0.5)
							st.flip = a * math.pi * 2
						end)
					end },
					{ 2.6, function()
						S.anim(0.15, function(a)
							st.y = 10 * (1 - a)
						end)
					end },
					{ 2.75, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 6, { tx = "TUM!", c = cW, size = 1.4 })
						S.fx("cloud", { c = CHALK, pos = P + UP, r = 5, time = 1.5 })
						S.show("smoke", P + UP * 1.5, { c = CHALK, n = 12, r = 5 })
						S.shake(P, 0.4)
						S.hit(u, P, 4, 7 * k, { knock = 14, stun = 0.5, fx = item.fx, bag = rec })
					end },
					{ 3.2, function()
						S.fade(top, 0.4)
						S.fade(felt, 0.4)
					end },
				})
			end, "cancellino")
		end,
	}
end
