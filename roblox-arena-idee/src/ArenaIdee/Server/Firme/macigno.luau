-- MACIGNO (stella B): davanti a te spunta una collinetta d'erba e in cima compare il macigno, che
-- traballa ("PRONTI... VIA!"). Per terra si segnano i punti dove rimbalzera'; poi rotola giu' e salta di
-- rimbalzo in rimbalzo verso il nemico, schiacciando chi c'e' sotto. All'ultimo salto si spacca in quattro
-- sassi che continuano a rotolare a ventaglio (le loro righe si accendono prima). Poi la collina rientra.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GRASS = Color3.fromRGB(110, 170, 70)
	local DIRT = Color3.fromRGB(140, 105, 70)
	local RED = Color3.fromRGB(255, 90, 60)

	local function rotY(v, ang)
		local c, s = math.cos(ang), math.sin(ang)
		return Vector3.new(v.X * c - v.Z * s, 0, v.X * s + v.Z * c)
	end

	local function run(rec, spot, dir)
		local u = S.owner(rec)
		local item = rec.item
		local k = S.mul(item)
		local sz = math.clamp(item.size or 1, 0.7, 1.6)
		local stone = item.colors[1] or Color3.fromRGB(130, 125, 120)
		local D = 4 * sz
		local hillPos = S.ground(G.pos(u) + dir * 5)
		local e = S.enemy(u, 35)
		if e then
			dir = G.flatDir(hillPos, G.pos(e))
		end
		rec.parts = {}

		-- 1) la collinetta e il macigno
		local hill = S.part({ shape = "Ball", size = Vector3.new(9, 9, 9) * sz, color = GRASS, mat = "Grass", cf = CFrame.new(hillPos - UP * 5 * sz) })
		rec.parts[1] = hill
		local hillH = 2.5 * sz
		S.fx("uproot", { pos = hillPos, r = 4 * sz })
		S.anim(0.5, function(a)
			if hill.Parent then
				hill.CFrame = CFrame.new(hillPos - UP * (4.5 * sz - hillH * S.ease.out(a) + hillH * 0))
			end
		end)
		local rock = S.model(item, { height = D })
		rec.model = rock
		local top = hillPos + UP * (hillH + 0.2)
		S.place(rock, CFrame.new(top + UP * 8))
		S.fly(rock, top + UP * 8, top, 0.4, 0, function()
			S.fx("thud", { pos = top, r = 2 })
			S.say(rock, "PRONTI...", stone, 0.7)
		end)

		-- i punti di rimbalzo
		local hops = {}
		local dists = { 7, 14, 21, 28 }
		for i = 1, #dists do
			hops[i] = S.ground(hillPos + dir * (dists[i] * math.clamp(item.speedMul or 1, 0.8, 1.4)))
		end

		S.seq({
			{ 0.6, function()
				if not (rock.Parent and S.alive(rec)) then
					return
				end
				-- traballa e segna i rimbalzi
				S.anim(0.6, function(a)
					if rock.Parent then
						S.place(rock, CFrame.new(top) * CFrame.Angles(math.sin(a * 30) * 0.15, 0, math.cos(a * 26) * 0.15))
					end
				end)
				for i = 1, #hops do
					S.warn(hops[i], D * 0.6 + 2, 0.7 + i * 0.4, RED)
				end
				S.fx("line", { from = hillPos + UP * 0.2, to = hops[#hops] + UP * 0.2, c = RED, w = D * 0.8 })
			end },
			-- 2) rotola giu' e rimbalza
			{ 1.2, function()
				if not (rock.Parent and S.alive(rec)) then
					return
				end
				S.say(rock, "VIA!", stone, 0.6)
				local side = Vector3.new(-dir.Z, 0, dir.X)
				local spin = 0
				local function hop(i, from)
					if not (rock.Parent and S.alive(rec)) then
						return
					end
					local to = hops[i] + UP * (D / 2)
					local arc = (i == 1) and 2 or (5 - i * 0.6)
					S.anim(0.4, function(a, dt)
						if rock.Parent then
							spin = spin + dt * 12
							local p = from:Lerp(to, a) + UP * (arc * 4 * a * (1 - a))
							S.place(rock, CFrame.new(p) * CFrame.fromAxisAngle(side, -spin))
						end
					end, function()
						if not (rock.Parent and S.alive(rec)) then
							return
						end
						S.hit(u, hops[i], D * 0.6 + 2, 7 * k, { bag = rec, fx = item.fx, knock = 45 })
						S.fx("thud", { pos = hops[i], r = D })
						S.shake(hops[i], 1.2)
						if i < #hops then
							S.show("label", hops[i], { tx = (i % 2 == 1) and "BUM!" or "BAM!", c = stone })
							hop(i + 1, to)
						else
							-- 3) si spacca in quattro sassi
							S.show("label", hops[i], { tx = "CRACK!", c = stone })
							S.show("props", to, { c = stone, n = 8, mode = "cube" })
							S.remove(rock)
							local base = hops[i]
							local angs = { -0.9, -0.3, 0.3, 0.9 }
							local stones = {}
							for j = 1, 4 do
								local d = rotY(dir, angs[j])
								S.fx("line", { from = base + UP * 0.2, to = base + d * 12 + UP * 0.2, c = RED, w = 1 })
								local pb = S.prop("rock", "rock", { stone, DIRT }, 1.4 * sz)
								rec.parts[#rec.parts + 1] = pb
								S.place(pb, CFrame.new(base + UP * 0.8))
								stones[j] = { m = pb, d = d }
							end
							S.say(base + UP * 3, "SASSI!", stone, 0.7)
							S.seq({
								{ 0.55, function()
									if not S.alive(rec) then
										return
									end
									for j = 1, 4 do
										local st = stones[j]
										local seen = {}
										local prev = base + UP * 0.8
										local sd = Vector3.new(-st.d.Z, 0, st.d.X)
										S.anim(0.8, function(a)
											if st.m.Parent then
												local p = S.ground(base + st.d * (12 * S.ease.out(a))) + UP * 0.8
												S.place(st.m, CFrame.new(p) * CFrame.fromAxisAngle(sd, -a * 14))
												S.sweep(u, prev, p, 1.5, 4 * k, { bag = rec, fx = item.fx, knock = 30 }, seen)
												prev = p
											end
										end, function()
											if st.m.Parent then
												S.fade(st.m, 0.5)
											end
										end)
									end
								end },
							})
						end
					end)
				end
				hop(1, top + UP * (D / 2))
			end },
			-- 4) la collina rientra
			{ 5.2, function()
				if hill.Parent then
					local cf = hill.CFrame
					S.anim(0.6, function(a)
						if hill.Parent then
							hill.CFrame = cf - UP * (hillH + 1) * a
						end
					end, function()
						S.remove(hill)
					end)
				end
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			rec.life = 6.5
			rec.expires = G.now() + 6.5
			run(rec, spot or S.front(u, 9), dir or S.dir(u))
		end,
		onEnd = function(rec)
			if rec.model and rec.model.Parent then
				S.fade(rec.model, 0.3)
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
