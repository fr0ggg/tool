-- RUTTO (stella B): davanti a te spunta una lattina gigante che trema ("SHAKE SHAKE!", la barra del GAS
-- si riempie); il tappo salta con un "PSST!", la schiuma trabocca e la lattina ti vola in bocca: "GLU GLU
-- GLU!". La butti via (CRUNCH), ti si gonfiano le guance e davanti a te si accende il cono d'avviso.
-- Poi il RUTTO: anelli sonori verdi partono a raffica e si allargano, lo schermo trema e chi e' nel cono
-- vola via scompigliato e confuso. Finale: un "burp." piccolino tutto attorno e "SCUSATE!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREEN = Color3.fromRGB(120, 230, 90)
	local FOAM = Color3.fromRGB(250, 250, 240)

	local function run(rec, dir)
		local u = S.owner(rec)
		local item = rec.item
		local k = S.mul(item)
		local sz = math.clamp(item.size or 1, 0.7, 2)
		local c = G.fxColor(item.fx, GREEN)
		local function ok()
			return S.alive(rec) and u and u.alive and u.root
		end
		local function head()
			return G.pos(u) + UP * 1.6
		end
		local function face()
			return S.dir(u, rec.ps.aim)
		end

		-- 1) la lattina spunta e trema
		local can = S.prop("drink", "soda", { item.colors[1], item.colors[2] or FOAM }, 3 * sz)
		rec.can = can
		local canAt = S.ground(G.pos(u) + dir * 3)
		S.place(can, CFrame.new(canAt))
		S.grow(can, 0.2, 1, 0.35)
		S.say(can, "SHAKE SHAKE!", item.colors[1], 0.9)
		S.show("meter", canAt + UP * 2, { tx = "GAS", c = c, dur = 0.9, h = 4 * sz })
		S.anim(0.9, function(a)
			if can.Parent then
				local j = Vector3.new(math.random() - 0.5, 0, math.random() - 0.5) * (0.5 * a)
				S.place(can, CFrame.new(canAt + j) * CFrame.Angles(0, a * 20, (math.random() - 0.5) * 0.3 * a))
			end
		end)
		S.seq({
			-- 2) il tappo salta, la schiuma esce e la lattina ti vola in bocca
			{ 0.9, function()
				if not (ok() and can.Parent) then
					return
				end
				local top = canAt + UP * 3 * sz
				local cap = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 0.9, 0.9), color = Color3.fromRGB(190, 190, 200), mat = "Metal", life = 1.4 })
				S.fly(cap, top, S.ground(top + dir * 4 + Vector3.new(-dir.Z, 0, dir.X) * 3) + UP * 0.2, 0.9, 7, function()
					S.fade(cap, 0.3)
				end, 3)
				S.say(top, "PSSST!", FOAM, 0.7)
				for i = 1, 4 do
					local f = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), color = FOAM, transp = 0.1, life = 1 })
					local off = Vector3.new(math.random() - 0.5, 0, math.random() - 0.5) * 2
					S.fly(f, top, top + off + UP * (1 + i * 0.5), 0.6, 0)
					S.fade(f, 0.9)
				end
				local from = canAt
				S.anim(0.4, function(a)
					if can.Parent and u.alive then
						local to = head() + face() * 1.2
						S.place(can, CFrame.new(from:Lerp(to, S.ease.out(a))) * CFrame.Angles(-math.rad(110) * a, 0, 0))
					end
				end)
				S.say(u.model, "GLU GLU GLU!", item.colors[1], 0.8)
			end },
			{ 1.35, function()
				if not (can.Parent and u.alive) then
					return
				end
				S.anim(0.35, function(a)
					if can.Parent and u.alive then
						S.place(can, CFrame.new(head() + face() * 1.2) * CFrame.Angles(-math.rad(110) - a * 0.4, 0, 0))
					end
				end)
			end },
			-- 3) la butti, le guance si gonfiano, avviso a cono
			{ 1.75, function()
				if not ok() then
					return
				end
				if can.Parent then
					local p = S.cf(can).Position
					local land = S.ground(G.pos(u) - face() * 5)
					S.fly(can, p, land + UP * 0.5, 0.5, 4, function()
						if can.Parent then
							S.say(land, "CRUNCH!", Color3.new(1, 1, 1), 0.6)
							S.anim(0.15, function(a)
								if can.Parent then
									pcall(function()
										can:ScaleTo(math.max(0.1, 1 - a * 0.7))
									end)
								end
							end)
							S.fade(can, 0.6)
						end
					end, 2)
				end
				local d = face()
				rec.aimDir = d
				local side = Vector3.new(-d.Z, 0, d.X)
				local cheeks = {}
				for i = -1, 1, 2 do
					cheeks[#cheeks + 1] = S.part({ shape = "Ball", size = Vector3.new(0.6, 0.6, 0.6), color = Color3.fromRGB(170, 230, 120), life = 0.75 })
				end
				S.anim(0.7, function(a)
					if not u.alive then
						return
					end
					local s = 0.6 + 0.9 * a
					for i = 1, 2 do
						local cp = cheeks[i]
						if cp.Parent then
							cp.Size = Vector3.new(s, s, s)
							cp.CFrame = CFrame.new(head() + face() * 0.5 + side * ((i == 1) and -0.7 or 0.7))
						end
					end
				end)
				S.say(u.model, "...!!!", c, 0.7)
				local g = S.ground(G.pos(u))
				for i = 1, 3 do
					S.warn(S.ground(g + d * (4 + i * 4.5)), 2 + i * 1.6 * sz, 0.7, c)
				end
			end },
			-- 4) BUUURP!
			{ 2.45, function()
				if not ok() then
					return
				end
				local d = rec.aimDir or face()
				local from = head()
				S.show("label", from + UP * 3, { tx = "BUUUUURP!", c = c, size = 2 })
				S.show("shake", G.pos(u), { r = 40, size = 2 })
				S.fx("cone", { c = c, dir = d, from = from, range = 18 * sz })
				for i = 1, 5 do
					G.after((i - 1) * 0.08, function()
						local ring = S.part({ shape = "Cylinder", size = Vector3.new(0.25, 2, 2), color = c, neon = true, transp = 0.25, life = 0.8 })
						S.anim(0.6, function(a)
							if ring.Parent then
								local r = 2 + 9 * sz * a
								ring.Size = Vector3.new(0.25, r, r)
								ring.Transparency = 0.25 + 0.75 * a
								local p = from + d * (1 + 17 * sz * a)
								ring.CFrame = CFrame.lookAt(p, p + d) * CFrame.Angles(0, math.pi / 2, 0)
							end
						end, function()
							S.remove(ring)
						end)
					end, "rutto anelli")
				end
				local n = S.cone(u, G.pos(u), d, 18 * sz, 70, 10 * k, { knock = 75, up = 25, fx = item.fx, bag = rec })
				local list = G.targets(u.team, G.pos(u), 18 * sz)
				for i = 1, #list do
					local o = list[i].u
					if G.flatDir(G.pos(u), G.pos(o)):Dot(d) > 0.5 then
						S.status(o, "confuse", 1.2, 1, u)
						S.show("glyphs", G.pos(o) + UP * 3, { tx = "@#!", c = c, mode = "burst", n = 4 })
					end
				end
				G.motion(u, "impulse", -d * 18 + UP * 12)
				if n > 0 then
					S.show("smoke", from + d * 6, { c = c, n = 5 })
				end
			end },
			-- 5) un burp piccolino tutto attorno (cerchio 0,5 s)
			{ 3.0, function()
				if ok() then
					S.warn(S.ground(G.pos(u)), 6, 0.55, c)
				end
			end },
			{ 3.55, function()
				if not ok() then
					return
				end
				S.say(u.model, "...burp.", c, 0.8)
				S.fx("pulse", { c = c, pos = G.pos(u), r = 6 })
				S.hit(u, S.ground(G.pos(u)), 6, 3 * k, { knock = 30, bag = rec })
			end },
			{ 4.3, function()
				if u and u.alive and u.model then
					S.say(u.model, "SCUSATE!", Color3.new(1, 1, 1), 1.1)
					S.show("smoke", G.pos(u) + UP * 2, { c = c, n = 3 })
				end
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 5.5
			rec.expires = G.now() + 5.5
			local u = S.owner(rec)
			run(rec, dir or S.dir(u))
		end,
		onEnd = function(rec)
			if rec.can and rec.can.Parent then
				S.fade(rec.can, 0.3)
			end
		end,
	}
end
