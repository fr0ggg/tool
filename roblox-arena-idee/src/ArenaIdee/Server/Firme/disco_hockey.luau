-- DISCO DA HOCKEY (stella L, throw): il disco che scivola e rallenta resta. In piu' alle spalle del
-- nemico sbuca da terra una PORTA DA HOCKEY con la rete e la lucetta rossa, e davanti a te si posa un
-- disco gigante: a terra si accende la linea del tiro (l'avviso). "TIRO!": il disco schizza, travolge il
-- nemico e lo spinge dentro la porta: la rete si chiude su di lui, "IN RETE!", e la lucetta gira: "GOL!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local POST = Color3.fromRGB(220, 30, 35)
	local NET = Color3.fromRGB(245, 245, 245)
	local LAMP = Color3.fromRGB(255, 40, 30)
	local ICE = Color3.fromRGB(170, 220, 255)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4.2
			rec.expires = G.now() + 4.2
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cP = item.colors[1] or Color3.fromRGB(25, 25, 28)
			local c = G.fxColor(item.fx, ICE)
			local s = math.clamp(item.size or 1, 0.8, 1.4)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local O = S.ground(G.pos(u))
				local P = S.ground(e and G.pos(e) or (O + dir * 14))
				local d = G.flatDir(O, P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local B = P + d * 3.5
				local A = O + d * 3
				local goal = S.face(B, -d)
				local L = 3.6
				local bits = {
					{ S.part({ size = Vector3.new(0.4, 4, 0.4), color = POST, life = L }), CFrame.new(-3, 2, 0) },
					{ S.part({ size = Vector3.new(0.4, 4, 0.4), color = POST, life = L }), CFrame.new(3, 2, 0) },
					{ S.part({ size = Vector3.new(6.4, 0.4, 0.4), color = POST, life = L }), CFrame.new(0, 4, 0) },
					{ S.part({ size = Vector3.new(6, 4, 0.15), color = NET, transp = 0.5, life = L }), CFrame.new(0, 2, 2.2) },
					{ S.part({ size = Vector3.new(0.15, 4, 2.2), color = NET, transp = 0.5, life = L }), CFrame.new(-3, 2, 1.1) },
					{ S.part({ size = Vector3.new(0.15, 4, 2.2), color = NET, transp = 0.5, life = L }), CFrame.new(3, 2, 1.1) },
				}
				local lamp = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = LAMP, life = L })
				local puck = S.part({ shape = "Cylinder", size = Vector3.new(0.8, 3, 3) * s, color = cP, mat = "Slate", life = L })
				local st = { y = -5, at = A, net = 0, lamp = false }
				S.loop(function(dt, t)
					if not puck.Parent then
						return false
					end
					local g = goal * CFrame.new(0, st.y, 0)
					for i = 1, #bits do
						local off = bits[i][2]
						if i >= 4 then
							-- la rete si gonfia verso il nemico quando si chiude
							off = off * CFrame.new(0, 0, -st.net * (i == 4 and 2.4 or 1))
						end
						bits[i][1].CFrame = g * off
					end
					lamp.CFrame = g * CFrame.new(0, 4.8, 1.5)
					lamp.Material = (st.lamp and math.floor(t * 8) % 2 == 0) and Enum.Material.Neon or Enum.Material.Glass
					puck.CFrame = CFrame.new(st.at + UP * 0.45 * s) * CFrame.Angles(0, t * 6, math.pi / 2)
					return S.alive(rec)
				end, L)
				S.anim(0.35, function(a)
					st.y = -5 + 5 * S.ease.back(a)
				end)
				S.fx("line", { c = c, from = A + UP * 0.2, to = B + UP * 0.2, w = 2.5 })
				S.warn(P, 3, 0.85, c)
				S.say(puck, "TIRO!", NET, 0.8)
				local seen = {}
				S.seq({
					{ 0.85, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						local last = st.at
						S.anim(0.3, function(a)
							st.at = A:Lerp(B - d * 0.5, a)
							if u.alive then
								S.sweep(u, last, st.at, 2 * s, 7 * k, { knock = 26, slow = 1.5, fx = item.fx, bag = rec }, seen)
							end
							last = st.at
						end)
						S.show("label", P + UP * 5, { tx = "SCIUUU!", c = c, size = 0.9 })
						S.warn(B, 3.2, 0.65, LAMP)
					end },
					-- la rete si chiude su chi c'e' dentro
					{ 1.5, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st.lamp = true
						S.anim(0.2, function(a)
							st.net = math.sin(a * math.pi)
						end)
						S.show("label", B + UP * 7, { tx = "GOL!", c = LAMP, size = 1.4 })
						S.show("spot", B, { c = LAMP, r = 3 })
						S.say(B + UP * 5, "IN RETE!", NET, 0.9)
						local _, list = S.hit(u, B, 3.2, 5 * k, { knock = 0, fx = item.fx, bag = rec })
						for i = 1, #list do
							S.status(list[i].u, "glue", 1.2, 1, u)
						end
					end },
					{ 2.8, function()
						st.lamp = false
						S.anim(0.4, function(a)
							st.y = -5 * a
						end)
						S.fade(puck, 0.4)
					end },
				})
			end, "disco_hockey")
		end,
	}
end
