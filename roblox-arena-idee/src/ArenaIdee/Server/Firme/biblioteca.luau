-- BIBLIOTECA (stella H, colpo dall'alto): dal cielo piomba sul nemico un librone pesante, "TUMP!". Poi la
-- copertina si apre da sola e si legge "C'ERA UNA VOLTA...": e' un LIBRO POP-UP! Le pagine si illuminano
-- (il cerchio d'avviso) e "POP!": dal libro scattano in piedi tre montagne di carta che lanciano in aria chi
-- c'e' sopra. Poi le montagne si ripiegano, il libro si richiude e sparisce in uno sbuffo di polvere.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PAPER = Color3.fromRGB(245, 238, 220)
	local COVER = Color3.fromRGB(130, 30, 35)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4
			rec.expires = G.now() + 4
			if not (u and u.alive and u.root) then
				return
			end
			local k = S.mul(item)
			local sz = math.clamp(item.size or 1, 0.8, 1.4)
			local cc = item.colors[1] or COVER
			local pc = item.colors[2] or PAPER
			local W, Lz = 4.5 * sz, 6.5 * sz
			local st = { P = S.ground(spot + dir * 10), drop = 25, open = math.pi, peak = 0 }
			local face = dir
			local coverL = S.part({ size = Vector3.new(W, 0.35, Lz), color = cc, life = 4 })
			local coverR = S.part({ size = Vector3.new(W, 0.35, Lz), color = cc, life = 4 })
			local pagesR = S.part({ size = Vector3.new(W - 0.3, 0.6, Lz - 0.4), color = pc, life = 4 })
			local pagesL = S.part({ size = Vector3.new(W - 0.3, 0.6, Lz - 0.4), color = pc, transp = 1, life = 4 })
			local peaks = {}
			for i = 1, 3 do
				peaks[i] = S.part({ shape = "Wedge", size = Vector3.new(2, 1, 2.4), color = (i == 2) and pc or (item.colors[3] or Color3.fromRGB(120, 190, 120)), mat = "Fabric", transp = 1, life = 4 })
			end
			local function put()
				if not coverL.Parent then
					return
				end
				local F = S.face(st.P + UP * (0.2 + st.drop), face)
				coverR.CFrame = F * CFrame.new(W / 2, 0, 0)
				pagesR.CFrame = F * CFrame.new(W / 2, 0.45, 0)
				pagesL.CFrame = F * CFrame.new(-W / 2, 0.45, 0)
				coverL.CFrame = F * CFrame.new(0, 0.9, 0) * CFrame.Angles(0, 0, -st.open) * CFrame.new(-W / 2, 0, 0)
				for i = 1, 3 do
					local hgt = math.max(0.05, st.peak * (i == 2 and 5 or 3.5) * sz)
					local x = (i - 2) * W * 0.6
					peaks[i].Size = Vector3.new(2 * sz, hgt, 2.4 * sz)
					peaks[i].CFrame = F * CFrame.new(x, 0.75 + hgt / 2, 0) * CFrame.Angles(0, (i == 1) and math.pi / 2 or -math.pi / 2, 0)
					peaks[i].Transparency = (st.peak > 0.02) and 0 or 1
				end
			end
			put()
			S.seq({
				{ 0.2, function()
					local e = S.enemy(u, 60)
					if e then
						st.P = S.ground(G.pos(e))
					end
					face = G.flatDir(G.pos(u), st.P)
					S.warn(st.P, W, 0.55, cc)
					S.anim(0.55, function(a)
						st.drop = 25 * (1 - a * a)
						put()
					end)
				end },
				{ 0.75, function()
					if not S.alive(rec) then
						return
					end
					st.drop = 0
					put()
					S.show("label", st.P + UP * 6, { tx = "TUMP!", c = cc })
					S.fx("thud", { pos = st.P, r = W })
					S.hit(u, st.P, W, 5 * k, { knock = 10, fx = item.fx, bag = rec })
				end },
				{ 1.0, function()
					if not S.alive(rec) then
						return
					end
					pagesL.Transparency = 0
					S.say(st.P + UP * 4, "C'ERA UNA VOLTA...", pc, 0.8)
					S.anim(0.4, function(a)
						st.open = math.pi * (1 - S.ease.out(a))
						put()
					end)
					S.warn(st.P, W + 0.5, 0.75, pc)
					S.show("sparkle", st.P + UP, { c = pc, n = 10 })
				end },
				{ 1.75, function()
					if not S.alive(rec) then
						return
					end
					S.anim(0.2, function(a)
						st.peak = S.ease.back(a)
						put()
					end)
					S.show("label", st.P + UP * 8, { tx = "POP!", c = cc, size = 1.5 })
					S.show("props", st.P + UP * 2, { mode = "wedge", c = pc, n = 10, r = 5, size = 0.5 })
					S.hit(u, st.P, W + 0.5, 11 * k, { knock = 15, up = 45, stun = 0.8, fx = item.fx, bag = rec })
				end },
				{ 2.7, function()
					if not coverL.Parent then
						return
					end
					S.anim(0.4, function(a)
						st.peak = 1 - a
						st.open = math.pi * a
						put()
					end, function()
						S.show("smoke", st.P + UP, { c = Color3.fromRGB(200, 190, 170), n = 4 })
						local list = { coverL, coverR, pagesL, pagesR }
						for i = 1, 4 do
							S.fade(list[i], 0.3)
						end
						for i = 1, 3 do
							S.remove(peaks[i])
						end
					end)
				end },
			})
		end,
	}
end
