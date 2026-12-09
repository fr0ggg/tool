-- BANCO DI SCUOLA (stella R, build): la barricata di banchi resta. In piu' suona l'ultima ora ed e' il momento
-- di mettere le SEDIE SUI BANCHI per le pulizie: un banco piomba sul nemico a gambe in giu' (il cerchio e'
-- l'avviso), "SOTTO IL BANCO!", poi ci atterra sopra una sedia capovolta, poi un altro banco e un'altra sedia:
-- "TOC! TOC!". La torre traballa sempre di piu', la striscia a terra avvisa da che parte cade e "ATTENZIONE!":
-- crolla di lato e lo travolge. Tutto in ordine per domani: "BUONA SERATA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(205, 160, 105)
	local GREY = Color3.fromRGB(150, 155, 165)
	local CHAIR = Color3.fromRGB(70, 130, 200)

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
			local k = S.mul(item)
			local cW = item.colors[1] or WOOD
			local cG = item.colors[2] or GREY
			local c = G.fxColor(item.fx, CHAIR)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				local E = P + d * 2
				local axis = UP:Cross(d)
				local Base = CFrame.lookAt(P, P + d)
				local L = 3.5
				-- pezzi della torre: { quale piano, misura, posizione nella torre, colore }
				local spec = {
					{ 1, Vector3.new(4.4, 0.3, 2.8), Vector3.new(0, 3.1, 0), cW },
					{ 1, Vector3.new(0.3, 3, 2.4), Vector3.new(-1.9, 1.5, 0), cG },
					{ 1, Vector3.new(0.3, 3, 2.4), Vector3.new(1.9, 1.5, 0), cG },
					{ 2, Vector3.new(2.2, 0.3, 2.2), Vector3.new(0, 3.4, 0), CHAIR },
					{ 2, Vector3.new(2.2, 1.8, 0.25), Vector3.new(0, 2.6, 1.2), CHAIR },
					{ 2, Vector3.new(0.25, 2.1, 1.8), Vector3.new(-0.9, 4.6, 0), cG },
					{ 2, Vector3.new(0.25, 2.1, 1.8), Vector3.new(0.9, 4.6, 0), cG },
					{ 3, Vector3.new(4.4, 0.3, 2.8), Vector3.new(0, 8.8, 0), cW },
					{ 3, Vector3.new(0.3, 3, 2.4), Vector3.new(-1.9, 7.2, 0), cG },
					{ 3, Vector3.new(0.3, 3, 2.4), Vector3.new(1.9, 7.2, 0), cG },
					{ 4, Vector3.new(2.2, 0.3, 2.2), Vector3.new(0, 9.1, 0), CHAIR },
					{ 4, Vector3.new(2.2, 1.8, 0.25), Vector3.new(0, 8.3, 1.2), CHAIR },
					{ 4, Vector3.new(0.25, 2.1, 1.8), Vector3.new(-0.9, 10.3, 0), cG },
					{ 4, Vector3.new(0.25, 2.1, 1.8), Vector3.new(0.9, 10.3, 0), cG },
				}
				local parts = {}
				for i = 1, #spec do
					parts[i] = S.part({ size = spec[i][2], color = spec[i][4], mat = (spec[i][4] == cW) and "Wood" or "SmoothPlastic", transp = 1, life = L })
				end
				local st = { drop = { 14, 14, 14, 14 }, on = { false, false, false, false }, tilt = 0, wob = 0 }
				S.loop(function(dt, t)
					if not parts[1].Parent then
						return false
					end
					local ang = st.tilt + math.sin(t * 14) * 0.06 * st.wob
					local R = CFrame.new(E) * CFrame.fromAxisAngle(axis, ang) * CFrame.new(-E) * Base
					for i = 1, #spec do
						local lv = spec[i][1]
						if st.on[lv] then
							parts[i].Transparency = 0
							parts[i].CFrame = R * CFrame.new(spec[i][3] + UP * st.drop[lv])
						end
					end
					return S.alive(rec)
				end, L)
				local function drop(lv, t0, txt)
					G.after(t0, function()
						st.on[lv] = true
						S.anim(0.25, function(a)
							st.drop[lv] = 14 * (1 - a * a)
						end, function()
							S.show("label", P + UP * (4 + lv * 2.5), { tx = txt, c = cW, size = 0.8 + lv * 0.1 })
						end)
					end, "banco_scuola piano")
				end
				S.say(P + UP * 7, "SEDIE SUI BANCHI!", CHAIR, 0.8)
				S.warn(P, 2.8, 0.75, c)
				drop(1, 0.5, "SOTTO IL BANCO!")
				drop(2, 0.95, "TOC!")
				drop(3, 1.2, "TOC!")
				drop(4, 1.45, "TOC!")
				S.seq({
					{ 0.76, function()
						if S.alive(rec) and u.alive then
							S.fx("thud", { pos = P, r = 3 })
							S.hit(u, P, 2.8, 4 * k, { knock = 2, stun = 0.7, fx = item.fx, bag = rec })
						end
					end },
					{ 1.7, function()
						st.wob = 1
						S.say(P + UP * 14, "ATTENZIONE!", Color3.fromRGB(255, 90, 60), 0.8)
						S.warn(P + d * 6, 3, 1.0, c)
						S.warn(P + d * 1.5, 2.6, 1.0, c)
					end },
					{ 2.45, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st.wob = 0
						S.anim(0.3, function(a)
							st.tilt = (math.pi / 2) * a * a
						end, function()
							S.show("label", P + d * 7 + UP * 4, { tx = "PATATRAC!", c = cW, size = 1.3 })
							S.fx("thud", { pos = P + d * 6, r = 4 })
							S.shake(P + d * 5, 0.8)
						end)
						G.after(0.25, function()
							if S.alive(rec) and u.alive then
								S.line(u, P - d, P + d * 11, 2.6, 9 * k, { knock = 18, up = 8, fx = item.fx, bag = rec })
							end
						end, "banco_scuola crollo")
					end },
					{ 3.0, function()
						S.say(P + d * 6 + UP * 5, "BUONA SERATA!", CHAIR, 0.6)
						for i = 1, #parts do
							S.fade(parts[i], 0.4)
						end
					end },
				})
			end, "banco_scuola")
		end,
	}
end
