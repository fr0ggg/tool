-- SCARPIERA (stella Q, build): la scarpiera che spara scarpe a raffica resta. In piu', come in un negozio
-- di scarpe, sotto i piedi del nemico scivola il MISURAPIEDI di metallo (il cerchio e' l'avviso) e il
-- cursore va su e giu': "TAGLIA 36...", "TAGLIA 41...", "TAGLIA 47!!". Allora dalla scarpiera parte la
-- scarpa della misura giusta, enorme, e gli atterra addosso: "CALZA A PENNELLO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(210, 170, 120)
	local BROWN = Color3.fromRGB(110, 70, 40)
	local SILVER = Color3.fromRGB(195, 200, 210)
	local BLACK = Color3.fromRGB(30, 30, 35)
	local SIZES = { "TAGLIA 36...", "TAGLIA 41...", "TAGLIA 47!!" }

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 3.6
			rec.expires = G.now() + 3.6
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			S.base(u, item, { pos = spot }, rec.ps)
			G.after(0.3, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local k = S.mul(item)
				local cW = item.colors[1] or WOOD
				local cB = item.colors[2] or BROWN
				local c = G.fxColor(item.fx, Color3.fromRGB(255, 200, 90))
				local e = S.enemy(u, 55)
				local A = S.ground(spot)
				local P = S.ground(e and G.pos(e) or (A + dir * 14))
				local d = G.flatDir(A, P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local L = 3
				local plate = S.part({ size = Vector3.new(2.6, 0.2, 5), color = SILVER, mat = "Metal", life = L })
				local heel = S.part({ size = Vector3.new(2.6, 0.7, 0.3), color = SILVER, mat = "Metal", life = L })
				local slider = S.part({ size = Vector3.new(2.8, 0.5, 0.35), color = BLACK, life = L })
				local st = { pos = A, z = 2 }
				S.loop(function(dt, t)
					if not plate.Parent then
						return false
					end
					local cf = S.face(st.pos + UP * 0.15, d)
					plate.CFrame = cf
					heel.CFrame = cf * CFrame.new(0, 0.35, 2.4)
					slider.CFrame = cf * CFrame.new(0, 0.3, st.z)
					return true
				end, L)
				S.anim(0.4, function(a)
					st.pos = A:Lerp(P, S.ease.out(a))
				end)
				S.say(A + UP * 6, "PROVIAMO LA MISURA!", cW, 0.6)
				S.warn(P, 4, 1.3, c)
				local zs = { -0.5, 1.2, -2.2 }
				for i = 1, 3 do
					G.after(0.3 + 0.3 * i, function()
						S.anim(0.2, function(a)
							st.z = st.z + (zs[i] - st.z) * a
						end)
						S.show("label", P + UP * (4 + i * 0.5), { tx = SIZES[i], c = (i == 3) and cB or BLACK, size = 0.7 + i * 0.15 })
					end, "scarpiera taglia")
				end
				G.after(0.7, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local shoe = S.prop("shoe", "shoe", { cB, cW }, 3.6)
					S.remove(shoe, 2.2)
					S.fly(shoe, A + UP * 4, P + UP * 1.8, 0.6, 12, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", P + UP * 6, { tx = "CALZA A PENNELLO!", c = cW, size = 1.2 })
						S.show("smoke", P, { c = cW, n = 5 })
						S.fx("thud", { pos = P, r = 4 })
						S.shake(P, 0.5)
						S.hit(u, P, 4, 10 * k, { knock = 10, up = 8, slow = 1.5, fx = item.fx, bag = rec })
						G.after(0.8, function()
							if shoe.Parent then
								S.fade(shoe, 0.3)
							end
						end, "scarpiera via")
					end, 1)
				end, "scarpiera scarpa")
				G.after(2.2, function()
					S.fade(plate, 0.3)
					S.fade(heel, 0.3)
					S.fade(slider, 0.3)
				end, "scarpiera misura via")
			end, "scarpiera misurapiedi")
		end,
	}
end
