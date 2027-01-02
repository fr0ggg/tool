-- PIRAMIDE (stella B): sotto il nemico la sabbia gira in cerchio (avviso), poi la piramide sale dal
-- terreno e lo solleva in aria. Sui quattro lati si aprono le porte di pietra e sparano getti di sabbia
-- ("SSSSS!") lungo le righe segnate. Infine in cima appare un sarcofago dorato che scivola giu' per la
-- rampa verso il nemico piu' vicino e lo travolge; si apre di botto ("BUH!") e sparisce nella sabbia.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SAND = Color3.fromRGB(235, 200, 120)
	local GOLD = Color3.fromRGB(255, 200, 60)
	local LAPIS = Color3.fromRGB(40, 70, 170)

	local function rotY(v, ang)
		local c, s = math.cos(ang), math.sin(ang)
		return Vector3.new(v.X * c - v.Z * s, 0, v.X * s + v.Z * c)
	end

	local function run(rec, spot, dir)
		local u = S.owner(rec)
		local item = rec.item
		local k = S.mul(item)
		local sz = math.clamp(item.size or 1, 0.7, 1.6)
		local c = G.fxColor(item.fx, item.colors[1] or SAND)
		local H = 9 * sz
		local R = 8 * sz
		local e = S.enemy(u, 30)
		local center = S.ground(e and G.pos(e) or (spot + dir * 5))
		local face = S.face(center, dir)
		rec.parts = {}

		-- 1) la sabbia gira: avviso
		S.warn(center, R, 0.9, c)
		S.show("ring", center, { c = c, r = R, dur = 0.9 })
		S.say(center + UP * 2, "SSSHHH...", c, 0.9)

		local pyr = S.model(item, { height = H })
		rec.model = pyr
		S.place(pyr, face * CFrame.new(0, -H - 1, 0))

		S.seq({
			-- 2) sale e solleva
			{ 0.9, function()
				if not (pyr.Parent and S.alive(rec)) then
					return
				end
				S.anim(0.5, function(a)
					if pyr.Parent then
						S.place(pyr, face * CFrame.new(0, -(H + 1) * (1 - S.ease.out(a)), 0))
					end
				end)
				S.fx("uproot", { pos = center, r = R })
				S.shake(center, 2)
				local list = G.targets(u.team, center, R)
				for i = 1, #list do
					local o = list[i].u
					S.hitOne(u, o, 8 * k, { bag = rec, fx = item.fx, knock = 10 })
					G.knock(o, UP * 80 + G.flatDir(center, G.pos(o)) * 15)
					S.say(G.pos(o) + UP * 3, "UOOOH!", Color3.new(1, 1, 1), 0.8)
				end
			end },
			-- 3) le porte si aprono: righe d'avviso
			{ 1.6, function()
				if not (pyr.Parent and S.alive(rec)) then
					return
				end
				S.say(center + UP * (H + 2), "SSSSS!", c, 1)
				for i = 0, 3 do
					local d = rotY(dir, i * math.pi / 2)
					local doorPos = center + d * (R * 0.55) + UP * 1.2
					local door = S.part({ size = Vector3.new(2.2, 2.4, 0.4) * sz, color = item.colors[2] or Color3.fromRGB(190, 150, 80), mat = "Sandstone", cf = S.face(doorPos, d) })
					rec.parts[#rec.parts + 1] = door
					local cf0 = door.CFrame
					S.anim(0.5, function(a)
						if door.Parent then
							door.CFrame = cf0 * CFrame.new(0, -1.2 * sz, 0) * CFrame.Angles(-(math.pi / 2) * S.ease.out(a), 0, 0) * CFrame.new(0, 1.2 * sz, 0)
						end
					end)
					S.fx("line", { from = S.ground(doorPos) + UP * 0.2, to = S.ground(doorPos + d * 16) + UP * 0.2, c = c, w = 2 })
				end
			end },
			-- 4) getti di sabbia
			{ 2.2, function()
				if not (pyr.Parent and S.alive(rec)) then
					return
				end
				for i = 0, 3 do
					local d = rotY(dir, i * math.pi / 2)
					local from = center + d * (R * 0.55) + UP * 1.2
					S.fx("cone", { c = c, dir = d, from = from, range = 16 })
					S.fx("cloud", { c = c, pos = from + d * 8, r = 3, time = 1 })
					S.cone(u, from, d, 16, 35, 5 * k, { bag = rec, fx = item.fx, knock = 40, slow = 1.5 })
				end
				S.show("smoke", center + UP * H * 0.5, { c = c, n = 8 })
			end },
			-- 5) il sarcofago scivola giu' per la rampa
			{ 3.0, function()
				if not (pyr.Parent and S.alive(rec)) then
					return
				end
				local t = S.enemy(u, 40)
				local d = t and G.flatDir(center, G.pos(t)) or dir
				local top = center + UP * (H + 0.5)
				local foot = S.ground(center + d * (R * 0.75))
				local stop = S.ground(foot + d * 14)
				local sar = S.prop("bed", "coffin", { GOLD, LAPIS }, 3 * sz)
				rec.parts[#rec.parts + 1] = sar
				S.place(sar, S.face(top, d))
				S.grow(sar, 0.2, 1, 0.3)
				S.say(sar, "TOC TOC...", GOLD, 0.8)
				S.fx("line", { from = top, to = foot + UP * 0.3, c = GOLD, w = 1.5 })
				S.fx("line", { from = foot + UP * 0.3, to = stop + UP * 0.3, c = GOLD, w = 2 })
				S.warn(S.ground((foot + stop) / 2), 3.5, 0.7, GOLD)
				S.seq({
					{ 0.7, function()
						if not (sar.Parent and S.alive(rec)) then
							return
						end
						local seen = {}
						local prev = top
						local slope = math.atan2(H, R * 0.75)
						S.anim(0.9, function(a)
							if not sar.Parent then
								return
							end
							local p, cf
							if a < 0.4 then
								p = top:Lerp(foot + UP * 0.6, a / 0.4)
								cf = S.face(p, d) * CFrame.Angles(-slope, 0, 0)
							else
								p = (foot + UP * 0.6):Lerp(stop + UP * 0.6, S.ease.out((a - 0.4) / 0.6))
								cf = S.face(p, d)
							end
							S.place(sar, cf)
							local hits = S.sweep(u, prev, p, 2.5 * sz, 10 * k, { bag = rec, fx = item.fx, knock = 70 }, seen)
							for i = 1, #hits do
								S.show("label", G.pos(hits[i]), { tx = "LARGO AL FARAONE!", c = GOLD })
							end
							prev = p
						end, function()
							if sar.Parent then
								S.say(sar, "BUH!", GOLD, 0.8)
								S.show("props", S.cf(sar).Position, { c = GOLD, n = 6, mode = "wedge" })
								S.fx("poof", { pos = stop, r = 3, c = c })
								G.after(0.6, function()
									if sar.Parent then
										S.fade(sar, 0.4)
									end
								end, "sarcofago")
							end
						end)
					end },
				})
			end },
			-- 6) la piramide sprofonda nella sabbia
			{ 5.5, function()
				if not (pyr.Parent and S.alive(rec)) then
					return
				end
				S.fx("uproot", { pos = center, r = R })
				S.anim(0.8, function(a)
					if pyr.Parent then
						S.place(pyr, face * CFrame.new(0, -(H + 1) * a * a, 0))
					end
				end, function()
					S.remove(pyr)
				end)
				for i = 1, #rec.parts do
					local p = rec.parts[i]
					if p.Parent and p:IsA("BasePart") then
						S.fade(p, 0.5)
					end
				end
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			rec.life = 7
			rec.expires = G.now() + 7
			run(rec, spot or S.front(u, 9), dir or S.dir(u))
		end,
		onEnd = function(rec)
			if rec.model and rec.model.Parent then
				S.fade(rec.model, 0.4)
			end
			if rec.parts then
				for i = 1, #rec.parts do
					local p = rec.parts[i]
					if p and p.Parent then
						S.fade(p, 0.3)
					end
				end
			end
		end,
	}
end
