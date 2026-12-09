-- ALBERO DI LIMONI (stella Q, build): l'alberello in vaso che spara limoni acerbi resta. In piu' attorno al
-- nemico spunta da terra una LIMONAIA, la casetta di vetro dove i limoni passano l'inverno (il cerchio e'
-- l'avviso): "CLACK!", le pareti si chiudono e lui resta dentro. Il sole scalda, "CHE CALDUCCIO...", e sui
-- vetri crescono limoni sempre piu' grossi, finche' non c'e' piu' posto: "TROPPI LIMONI!", la limonaia
-- scoppia e lo spedisce fuori in una pioggia di spremuta.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GLASS = Color3.fromRGB(190, 235, 245)
	local FRAME = Color3.fromRGB(70, 120, 60)
	local YELLOW = Color3.fromRGB(255, 225, 40)
	local HW = 3.6

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4
			rec.expires = G.now() + 4
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cF = item.colors[1] or FRAME
			local cY = item.colors[2] or YELLOW
			local c = G.fxColor(item.fx, cY)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local N = { d, -d, side, -side }
				local L = 3.4
				local walls, lemons = {}, {}
				for i = 1, 4 do
					walls[i] = S.part({ size = Vector3.new(HW * 2, 5, 0.2), color = GLASS, mat = "Glass", transp = 0.45, life = L })
					lemons[i] = S.part({ shape = "Ball", size = Vector3.new(0.3, 0.3, 0.3), color = cY, life = L })
				end
				local roof = S.part({ size = Vector3.new(HW * 2 + 0.6, 0.3, HW * 2 + 0.6), color = cF, mat = "Wood", transp = 1, life = L })
				local st = { up = 0, out = 0, tilt = 0, lem = 0.3, roof = 0 }
				S.loop(function(dt, t)
					if not roof.Parent then
						return false
					end
					local y = 2.5 - 5.2 * (1 - st.up)
					for i = 1, 4 do
						local n = N[i]
						local W = P + n * (HW + st.out) + UP * (y + st.out * 0.6)
						walls[i].CFrame = CFrame.lookAt(W, W + n) * CFrame.Angles(-st.tilt, 0, 0)
						local s = st.lem * (1 + 0.05 * math.sin(t * 9 + i))
						lemons[i].Size = Vector3.new(s, s * 0.8, s * 0.8)
						lemons[i].CFrame = CFrame.new(W - n * (0.2 + s / 2) + UP * 0.6)
					end
					roof.CFrame = CFrame.new(P + UP * (5.1 + st.out * 2 + (1 - st.roof) * 6))
					return S.alive(rec)
				end, L)
				S.say(P + UP * 7, "IN LIMONAIA!", cF, 0.7)
				S.warn(P, HW, 0.8, c)
				S.anim(0.75, function(a)
					st.up = S.ease.out(a)
				end)
				S.seq({
					{ 0.8, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						roof.Transparency = 0
						S.anim(0.2, function(a)
							st.roof = a
						end)
						S.show("label", P + UP * 7, { tx = "CLACK!", c = cF, size = 1 })
						S.hit(u, P, HW, 3 * k, { stun = 1.1, fx = item.fx, bag = rec })
					end },
					{ 1.0, function()
						S.say(P + UP * 9, "CHE CALDUCCIO...", Color3.fromRGB(255, 170, 60), 0.8)
						S.show("sparkle", P + UP * 6, { c = Color3.fromRGB(255, 200, 80), n = 8 })
						S.anim(0.9, function(a)
							st.lem = 0.3 + 2.4 * a
						end)
					end },
					{ 1.6, function()
						S.say(P + UP * 9, "TROPPI LIMONI!", cY, 0.6)
						S.warn(P, 7, 0.65, c)
					end },
					{ 2.25, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.anim(0.4, function(a)
							st.out = 7 * S.ease.out(a)
							st.tilt = 1.2 * a
						end)
						S.show("label", P + UP * 7, { tx = "SPRUZZ!", c = cY, size = 1.4 })
						S.show("confetti", P + UP * 3, { c = cY, c2 = GLASS, n = 12 })
						S.fx("blast", { c = c, pos = P, r = 7 })
						S.hit(u, P, 7, 9 * k, { knock = 22, up = 10, fx = item.fx, bag = rec })
					end },
					{ 2.7, function()
						for i = 1, 4 do
							S.fade(walls[i], 0.35)
							S.fade(lemons[i], 0.35)
						end
						S.fade(roof, 0.35)
					end },
				})
			end, "albero_limoni")
		end,
	}
end
