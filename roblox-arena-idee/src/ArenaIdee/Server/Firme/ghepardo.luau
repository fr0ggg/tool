-- GHEPARDO (stella D, potere): corri veloce come sempre, e accanto a te compare un ghepardo che si
-- accuccia con la coda dritta ("GRRR..."). Sul terreno si accendono i cerchi dei nemici che ha
-- puntato; poi scatta come un lampo giallo a zig-zag passando attraverso di loro, lasciando solchi e
-- polvere. Chi viene attraversato resta stordito con tre stelline che gli girano attorno alla testa.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(255, 200, 50)
	local SOIL = Color3.fromRGB(90, 65, 40)

	local function run(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local dir = S.dir(u, ps.aim)
		local side = Vector3.new(-dir.Z, 0, dir.X)
		local p0 = S.ground(G.pos(u) + side * 3)
		local cat = S.model(item, { height = 2.6 })
		S.place(cat, S.face(p0, dir))
		S.fx("poof", { pos = p0, r = 2, c = GOLD })
		S.pose(cat, "Tail", CFrame.Angles(math.rad(70), 0, 0), 0.3)
		S.say(cat, "GRRR...", GOLD, 0.9)
		-- si accuccia
		S.anim(0.5, function(a)
			if cat.Parent then
				S.place(cat, S.face(p0 - UP * 0.5 * a, dir))
			end
		end)
		local path = { p0 }
		S.seq({
			{ 0.3, function()
				if not u.alive then
					return
				end
				local list = S.targets(u.team, G.pos(u), 40)
				table.sort(list, function(x, y)
					return x.d < y.d
				end)
				for i = 1, math.min(3, #list) do
					local tp = S.ground(G.pos(list[i].u))
					path[#path + 1] = tp
					S.warn(tp, 3, 0.8, GOLD)
				end
				local last = path[#path]
				local prev = path[#path - 1] or (last - dir)
				path[#path + 1] = S.ground(last + G.flatDir(prev, last) * ((#path > 1) and 8 or 25))
			end },
			{ 1.1, function()
				if not (cat.Parent and u.alive) then
					return
				end
				S.say(cat, "ZAAAP!", GOLD, 0.6)
				S.fx("dash", { model = cat, c = GOLD })
				local lens, total = {}, 0
				for i = 2, #path do
					lens[i] = (path[i] - path[i - 1]).Magnitude
					total = total + lens[i]
				end
				local seen, dizzy = {}, {}
				local prev = path[1]
				local mark, gait, furrows = 0, 0, 0
				S.anim(math.clamp(total / 80, 0.3, 0.9), function(a)
					if not cat.Parent then
						return
					end
					-- punto lungo la spezzata
					local dist = total * a
					local p, d = path[#path], dir
					for i = 2, #path do
						if dist <= lens[i] then
							p = path[i - 1]:Lerp(path[i], lens[i] > 0 and dist / lens[i] or 1)
							d = G.flatDir(path[i - 1], path[i])
							break
						end
						dist = dist - lens[i]
					end
					S.place(cat, S.face(p, d))
					local hit = S.sweep(u, prev + UP, p + UP, 2.5, 7 * k, { knock = 25, fx = item.fx, bag = bag }, seen)
					for j = 1, #hit do
						S.status(hit[j], "stun", 1.2, 1, u)
						dizzy[#dizzy + 1] = { t = hit[j], stars = {
							S.part({ size = Vector3.new(0.5, 0.5, 0.5), shape = "Ball", color = GOLD, neon = true, life = 2 }),
							S.part({ size = Vector3.new(0.5, 0.5, 0.5), shape = "Ball", color = GOLD, neon = true, life = 2 }),
							S.part({ size = Vector3.new(0.5, 0.5, 0.5), shape = "Ball", color = GOLD, neon = true, life = 2 }),
						} }
					end
					if furrows < 10 and a * total - mark > 3 then
						mark = a * total
						furrows = furrows + 1
						S.part({ size = Vector3.new(0.6, 0.1, 3), cf = S.face(p + UP * 0.05, d), color = SOIL, life = 2.5 })
						S.fx("poof", { pos = p, r = 1, c = SOIL })
						gait = -gait + 0.7
						S.pose(cat, "LegFL", CFrame.Angles(gait, 0, 0), 0.06)
						S.pose(cat, "LegBR", CFrame.Angles(gait, 0, 0), 0.06)
						S.pose(cat, "LegFR", CFrame.Angles(-gait, 0, 0), 0.06)
						S.pose(cat, "LegBL", CFrame.Angles(-gait, 0, 0), 0.06)
					end
					prev = p
				end, function()
					if cat.Parent then
						S.say(cat, "PRRR!", GOLD, 0.6)
						S.fade(cat, 0.6)
					end
				end)
				-- stelline che girano attorno alla testa di chi e' stato attraversato
				S.loop(function(dt, t)
					if t > 2 then
						return false
					end
					for i = 1, #dizzy do
						local dz = dizzy[i]
						for j = 1, 3 do
							local st = dz.stars[j]
							if st.Parent and dz.t.alive then
								local ang = t * 8 + j * 2.1
								st.CFrame = CFrame.new(G.pos(dz.t) + UP * 3 + Vector3.new(math.cos(ang), 0, math.sin(ang)) * 1.4)
							end
						end
					end
					return true
				end, 2.2)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			run(ps, item)
		end,
	}
end
