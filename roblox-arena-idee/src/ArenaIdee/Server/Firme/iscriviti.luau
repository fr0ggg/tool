-- ISCRIVITI (stella G, trappola): i cartelli appiccicosi si piantano come sempre. In piu' sotto il nemico
-- spunta da terra un BOTTONE rosso gigante e sopra di lui scende un enorme dito indice (cerchio a terra,
-- "ISCRIVITI!"). "CLICK!": il dito preme il bottone, chi c'e' sopra resta incollato e sopra la sua testa
-- appare una campanella che suona due volte, "DLIN! DLIN!", con onde che spingono via chi e' vicino.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(230, 40, 40)
	local WHITE = Color3.fromRGB(250, 250, 250)
	local BELL = Color3.fromRGB(255, 210, 60)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 5
			rec.expires = G.now() + 5
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cr = item.colors[1] or RED
			local cw = item.colors[2] or WHITE
			local fxc = G.fxColor(item.fx, cr)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 45)
				local P = S.ground(e and G.pos(e) or (typeof(spot) == "Vector3" and spot or S.front(u, 12)))
				local base = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 6, 6), cf = CFrame.new(P - UP * 0.4) * CFrame.Angles(0, 0, math.pi / 2), color = cw, life = 2.6 })
				local knob = S.part({ shape = "Cylinder", size = Vector3.new(1, 4.4, 4.4), cf = CFrame.new(P - UP * 0.4) * CFrame.Angles(0, 0, math.pi / 2), color = cr, mat = "Glass", life = 2.6 })
				local finger = S.prop("glove", "finger", { Color3.fromRGB(255, 205, 170), cw }, 4)
				S.remove(finger, 2)
				local fy = 14
				local function placeFinger()
					if finger.Parent then
						S.place(finger, CFrame.new(P + UP * fy) * CFrame.Angles(math.pi, 0, 0))
					end
				end
				placeFinger()
				S.warn(P, 4.5, 0.8, fxc)
				S.say(P + UP * 5, "ISCRIVITI!", cr, 0.8)
				S.anim(0.3, function(a)
					if base.Parent then
						local y = -0.4 + 0.65 * S.ease.back(a)
						base.CFrame = CFrame.new(P + UP * y) * CFrame.Angles(0, 0, math.pi / 2)
						knob.CFrame = CFrame.new(P + UP * (y + 0.6)) * CFrame.Angles(0, 0, math.pi / 2)
					end
					fy = 14 - 6 * a
					placeFinger()
				end)
				S.seq({
					{ 0.8, function()
						S.anim(0.1, function(a)
							fy = 8 - 6.5 * a
							placeFinger()
							if knob.Parent then
								knob.Size = Vector3.new(1 - 0.7 * a, 4.4, 4.4)
							end
						end)
					end },
					{ 0.9, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 5, { tx = "CLICK!", c = cr, size = 1.3 })
						S.shake(P, 0.6)
						local n, list = S.hit(u, P, 4.5, 8 * k, { knock = 0, fx = item.fx, bag = rec })
						for i = 1, #list do
							S.status(list[i].u, "glue", 1.4, 1, u)
							S.show("label", list[i].u, { tx = "+1 ISCRITTO", c = cw, size = 0.8 })
						end
						S.fade(finger, 0.3)
						S.fade(base, 1.2)
						S.fade(knob, 1.2)
					end },
					{ 1.0, function()
						if not S.alive(rec) then
							return
						end
						-- la campanella delle notifiche
						local bell = S.part({ shape = "Ball", size = Vector3.new(2.4, 2.6, 2.4), cf = CFrame.new(P + UP * 7), color = BELL, mat = "Metal", life = 1.5 })
						local lip = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 3.2, 3.2), cf = CFrame.new(P + UP * 6) * CFrame.Angles(0, 0, math.pi / 2), color = BELL, mat = "Metal", life = 1.5 })
						S.anim(1.3, function(a)
							local sw = math.sin(a * math.pi * 6) * 0.5
							local cf = CFrame.new(P + UP * 8.2) * CFrame.Angles(0, 0, sw)
							if bell.Parent then
								bell.CFrame = cf * CFrame.new(0, -1.2, 0)
								lip.CFrame = cf * CFrame.new(0, -2.2, 0) * CFrame.Angles(0, 0, math.pi / 2)
							end
						end)
						S.warn(P, 6.5, 0.6, BELL)
						for j = 1, 2 do
							G.after(0.6 + (j - 1) * 0.45, function()
								if not (S.alive(rec) and u.alive) then
									return
								end
								S.say(P + UP * 10, "DLIN!", BELL, 0.4)
								S.show("ring", P + UP * 2, { c = BELL, r = 6.5, n = 1 })
								S.hit(u, P, 6.5, 3 * k, { knock = 35, fx = item.fx, bag = rec })
							end, "iscriviti dlin")
						end
					end },
				})
			end, "iscriviti bottone")
		end,
	}
end
