-- MELA CARAMELLATA (stella L, throw): la mela che si incolla al nemico e gli toglie i salti resta. In piu'
-- sopra di lui compare il PENTOLONE del caramello della sagra, che si inclina piano: "ATTENTO, SCOTTA!"
-- (la pozza dorata a terra e' l'avviso). Una colata lucida gli scende in testa e lo chiude in un guscio
-- rosso e brillante come una mela candita: "CANDITO!". Il guscio scricchiola, "CRIC... CRIC...", e si
-- spacca in mille schegge di zucchero: "CRACK!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(210, 30, 40)
	local CARAMEL = Color3.fromRGB(215, 140, 50)
	local POT = Color3.fromRGB(90, 90, 100)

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
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cR = item.colors[1] or RED
			local cC = item.colors[2] or CARAMEL
			local c = G.fxColor(item.fx, cC)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 50)
				local P = S.ground(e and G.pos(e) or spot)
				local L = 3.1
				local side = G.flatDir(G.pos(u), P)
				if side.Magnitude < 0.1 then
					side = dir
				end
				local pivot = P - side * 2.2 + UP * 11
				local pot = S.part({ shape = "Cylinder", size = Vector3.new(3, 4.2, 4.2), color = POT, mat = "Metal", life = L })
				local goo = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 3.8, 3.8), color = cC, life = L })
				local stream = S.part({ size = Vector3.new(0.9, 0.1, 0.9), color = cC, transp = 1, life = L })
				local pool = S.part({ shape = "Cylinder", size = Vector3.new(0.1, 1, 1), color = cC, transp = 0.3, life = L })
				local st = { tilt = 0, flow = 0, pool = 1 }
				S.loop(function(dt, t)
					if not pot.Parent then
						return false
					end
					local cf = S.face(pivot, side) * CFrame.Angles(-st.tilt, 0, 0)
					pot.CFrame = cf * CFrame.Angles(0, 0, math.pi / 2)
					goo.CFrame = cf * CFrame.new(0, 1.4, 0) * CFrame.Angles(0, 0, math.pi / 2)
					local lip = (cf * CFrame.new(0, 1.5, -2)).Position
					if st.flow > 0 then
						local bottom = lip:Lerp(P + UP * 0.2, st.flow)
						stream.Transparency = 0.1
						stream.Size = Vector3.new(0.9, math.max(0.1, (lip - bottom).Magnitude), 0.9)
						stream.CFrame = CFrame.new((lip + bottom) / 2)
					else
						stream.Transparency = 1
					end
					pool.Size = Vector3.new(0.1, st.pool, st.pool)
					pool.CFrame = CFrame.new(P + UP * 0.06) * CFrame.Angles(0, 0, math.pi / 2)
					return S.alive(rec) or t < L
				end, L)
				S.say(pivot + UP * 3, "ATTENTO, SCOTTA!", cC, 0.9)
				S.warn(P, 3.5, 1.2, c)
				S.anim(0.5, function(a)
					st.tilt = 1.1 * S.ease.out(a)
					st.pool = 1 + 5 * a
				end)
				local shell
				S.seq({
					{ 0.6, function()
						S.anim(0.4, function(a)
							st.flow = a
						end)
					end },
					{ 1.0, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						shell = S.part({ shape = "Ball", size = Vector3.new(5, 6, 5), color = cR, mat = "Glass", transp = 0.35, life = 2, cf = CFrame.new(P + UP * 3) })
						S.show("label", P + UP * 8, { tx = "CANDITO!", c = cR, size = 1.2 })
						S.hit(u, P, 3.5, 6 * k, { knock = 0, stun = 0.9, fx = item.fx, bag = rec })
					end },
					{ 1.3, function()
						st.flow = 0
						S.anim(0.4, function(a)
							st.tilt = 1.1 * (1 - a)
						end)
						S.say(P + UP * 7, "CRIC... CRIC...", Color3.new(1, 1, 1), 0.7)
						S.warn(P, 4, 0.7, c)
					end },
					{ 2.0, function()
						if shell and shell.Parent then
							shell:Destroy()
						end
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 8, { tx = "CRACK!", c = cC, size = 1.4 })
						S.show("props", P, { mode = "wedge", c = cR, n = 12, r = 7, size = 0.6 })
						S.hit(u, P, 4, 8 * k, { knock = 24, up = 10, fx = item.fx, bag = rec })
					end },
					{ 2.4, function()
						for _, p in ipairs({ pot, goo, stream, pool }) do
							S.fade(p, 0.5)
						end
					end },
				})
			end, "mela_caramellata")
		end,
	}
end
