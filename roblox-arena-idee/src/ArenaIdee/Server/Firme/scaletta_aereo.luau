-- SCALETTA DELL'AEREO (stella P, build): la scaletta su cui sali a salutare dall'alto resta. In piu' dietro
-- al nemico arriva in retromarcia una seconda scaletta, "BIP BIP BIP", coi gradini che scendono verso di
-- lui. In cima si apre la porticina ed esce la VALIGIA VIP con gli occhiali da sole: "CIAO CIAO, FANS!".
-- Saluta, si siede sul corrimano e scivola giu' "WHEEE!" (il cerchio in fondo e' l'avviso), poi salta dritta
-- in testa al nemico: "AUTOGRAFO!", tra i flash dei fotografi.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(240, 242, 245)
	local GREY = Color3.fromRGB(130, 135, 145)
	local PINK = Color3.fromRGB(240, 90, 170)
	local BLACK = Color3.fromRGB(20, 20, 25)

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
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cW = item.colors[1] or WHITE
			local cG = item.colors[2] or GREY
			local c = G.fxColor(item.fx, PINK)
			local L = 4
			print("DBGSTART", rec.expires - G.now())
			G.after(0.5, function() print("DBGHALF", S.alive(rec), rec.expires - G.now(), u.alive) end, "dbg")
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 60)
				local P = S.ground(e and G.pos(e) or S.front(u, 14))
				local d = G.flatDir(G.pos(u), P)
				local st = { back = 16, door = 0, ride = nil, wave = 0 }
				local Q = P
				-- la rampa (cuneo) scende verso il nemico: la parte alta e' dietro di lui
				local ramp = S.part({ shape = "Wedge", size = Vector3.new(4, 6, 9), color = cW, mat = "Metal", life = L })
				local deck = S.part({ size = Vector3.new(4, 0.5, 3), color = cW, mat = "Metal", life = L })
				local truck = S.part({ size = Vector3.new(4.4, 1.4, 12), color = cG, life = L })
				local rail = S.part({ size = Vector3.new(0.3, 0.3, 11), color = cG, mat = "Metal", life = L })
				local door = S.part({ size = Vector3.new(3, 4.2, 0.3), color = cG, life = L })
				-- la valigia vip
				local bagp = S.part({ size = Vector3.new(2.4, 3, 1.2), color = c, life = L, transp = 1 })
				local shades = S.part({ size = Vector3.new(2, 0.5, 0.2), color = BLACK, life = L, transp = 1 })
				local handle = S.part({ size = Vector3.new(1.2, 0.3, 0.3), color = BLACK, life = L, transp = 1 })
				S.loop(function(dt, t)
					if not (ramp.Parent and S.alive(rec)) then
						return false
					end
					local O = P + d * st.back
					local f = S.face(O, -d) -- guarda verso il nemico
					truck.CFrame = f * CFrame.new(0, 0.7, 1.5)
					ramp.CFrame = f * CFrame.new(0, 4.4, 0.5)
					deck.CFrame = f * CFrame.new(0, 7.15, 6.5)
					rail.CFrame = f * CFrame.new(-1.8, 5.6, 0.5) * CFrame.Angles(-math.atan2(6, 9), 0, 0)
					door.CFrame = f * CFrame.new(-1.5, 9.5, 8) * CFrame.Angles(0, -st.door * 1.6, 0) * CFrame.new(1.5, 0, 0)
					local bcf
					if st.ride then
						bcf = st.ride
					else
						bcf = f * CFrame.new(0, 9, 7) * CFrame.Angles(0, 0, math.sin(st.wave * 18) * 0.25 * st.wave)
					end
					bagp.CFrame = bcf
					shades.CFrame = bcf * CFrame.new(0, 0.6, -0.65)
					handle.CFrame = bcf * CFrame.new(0, 1.65, 0)
					return true
				end, L)
				S.anim(0.6, function(a)
					st.back = 16 - 10.5 * S.ease.out(a)
				end)
				S.say(P + d * 10 + UP * 5, "BIP BIP BIP", Color3.fromRGB(255, 200, 60), 0.6)
				S.seq({
					{ 0.7, function()
						S.anim(0.3, function(a)
							st.door = a
						end)
						bagp.Transparency = 0
						shades.Transparency = 0
						handle.Transparency = 0
						S.say(bagp, "CIAO CIAO, FANS!", c, 0.9)
						S.anim(0.6, function(a)
							st.wave = a
						end)
					end },
					{ 1.35, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						Q = S.ground(e and e.alive and G.pos(e) or P)
						print("DBG0", tostring(P), tostring(e and G.pos(e)), tostring(G.pos(u)))
						S.warn(Q, 3.6, 1.05, c)
						S.say(bagp, "WHEEE!", c, 0.6)
						-- scivola sul corrimano, dall'alto in basso
						local top = P + d * 11.2 + UP * 9
						local low = P + d * 2.5 + UP * 3.3
						local side = Vector3.new(-d.Z, 0, d.X)
						S.anim(0.45, function(a)
							local pos = top:Lerp(low, a * a) + side * 1.8
							st.ride = CFrame.lookAt(pos, pos - d) * CFrame.Angles(-0.6, 0, 0)
						end, function()
							-- salto finale ad arco sulla testa del nemico
							local from = low + side * 1.8
							S.anim(0.4, function(a)
								local pos = from:Lerp(Q + UP * 4, a) + UP * (5 * 4 * a * (1 - a))
								st.ride = CFrame.new(pos) * CFrame.Angles(a * 6.3, 0, 0)
							end)
						end)
					end },
					{ 2.4, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", Q + UP * 8, { tx = "AUTOGRAFO!", c = c, size = 1.3 })
						S.fx("thud", { pos = Q, r = 3.5 })
						do local ee = S.enemy(u, 80); print("DBG", tostring(Q), tostring(ee and G.pos(ee)), tostring(G.pos(u)), S.alive(rec)) end
						S.hit(u, Q, 3.6, 11 * k, { knock = 20, up = 10, stun = 0.7, fx = item.fx, bag = rec })
						S.show("flash", Q, { c = Color3.new(1, 1, 1), r = 10 })
						S.show("sparkle", Q + UP * 4, { c = Color3.new(1, 1, 1), n = 10 })
						S.show("confetti", Q + UP * 4, { c = c, c2 = cW, n = 12 })
					end },
					{ 2.7, function()
						local from = st.ride and st.ride.Position or P + UP * 4
						S.anim(0.4, function(a)
							st.ride = CFrame.new(from + d * 6 * a + UP * (6 * math.sin(a * math.pi)))
						end)
						S.say(P + UP * 6, "FLASH! FLASH!", WHITE, 0.6)
					end },
					{ 3.2, function()
						for _, p in ipairs({ ramp, deck, truck, rail, door, bagp, shades, handle }) do
							S.fade(p, 0.4)
						end
					end },
				})
			end, "scaletta vip")
		end,
	}
end
