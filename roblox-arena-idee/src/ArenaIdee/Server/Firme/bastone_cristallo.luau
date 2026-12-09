-- BASTONE DI CRISTALLO (stella J, beam): il raggio gelido congela come sempre. Al primo colpo e poi ogni
-- terzo, sotto il nemico si accende un anello di brina e dal terreno sale un GHIACCIOLO gigante con lo
-- stecco di legno: il nemico ci resta chiuso dentro come il gusto del giorno ("GUSTO NEMICO!"). Il
-- ghiacciolo gocciola, si crepa (secondo avviso) e poi "CRUNCH!": un morso invisibile gli porta via la
-- punta e tutto va in mille cubetti che lo sbalzano via. Lo stecco cade per terra.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local ICE = Color3.fromRGB(190, 235, 255)
	local WOOD = Color3.fromRGB(215, 175, 120)
	local WHITE = Color3.fromRGB(250, 252, 255)

	local function popsicle(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 55)
		if not e then
			return
		end
		w.iceBusy = G.now() + 2.8
		local k = S.mul(item)
		local syrup = item.colors[3] or Color3.fromRGB(120, 200, 255)
		local c = G.fxColor(item.fx, item.colors[2] or ICE)
		local sz = math.clamp(item.size or 1, 0.8, 1.4)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		S.warn(P, 3, 0.7, c)
		S.show("ring", P + UP * 0.2, { c = c, r = 3, dur = 0.7 })
		local block = S.part({ size = Vector3.new(4, 5, 4) * sz, color = syrup:Lerp(ICE, 0.5), mat = "Glass", transp = 0.4, life = 2.6 })
		local tip = S.part({ size = Vector3.new(4, 1.6, 4) * sz, color = syrup:Lerp(ICE, 0.3), mat = "Glass", transp = 0.35, life = 2.6 })
		local stick = S.part({ size = Vector3.new(1, 3, 0.35) * sz, color = WOOD, mat = "Wood", life = 2.6 })
		local st = { rise = 0, shake = 0, tipOn = true }
		local face = S.face(P, d)
		S.loop(function(dt, tt)
			if not block.Parent then
				return false
			end
			local jig = math.sin(tt * 60) * 0.12 * st.shake
			local cf = face * CFrame.new(jig, (-6 + 6.6 * st.rise) * sz, 0)
			block.CFrame = cf * CFrame.new(0, 3.1 * sz, 0)
			if st.tipOn then
				tip.CFrame = cf * CFrame.new(0, 6.4 * sz, 0)
			end
			stick.CFrame = cf * CFrame.new(0, -0.5 * sz, 0)
			return true
		end, 2.6)
		S.seq({
			-- il ghiacciolo sale e lo chiude dentro
			{ 0.7, function()
				if not u.alive then
					return
				end
				S.anim(0.2, function(a)
					st.rise = S.ease.back(a)
				end)
				S.show("label", P + UP * 9, { tx = "GUSTO NEMICO!", c = c, size = 1 })
				S.hit(u, P, 3, 6 * k, { knock = 0, freeze = 1.3, fx = item.fx, bag = w })
				S.show("sparkle", P + UP * 4, { c = WHITE, n = 6 })
			end },
			-- gocciola e si crepa: secondo avviso
			{ 1.2, function()
				if not block.Parent then
					return
				end
				st.shake = 1
				S.warn(P, 3.6, 0.6, WHITE)
				S.say(P + UP * 8, "CRIC... CRAC...", c, 0.6)
				for i = 1, 3 do
					local drop = S.part({ shape = "Ball", size = Vector3.new(0.4, 0.4, 0.4), color = syrup, neon = true, life = 0.7 })
					local from = P + Vector3.new((i - 2) * 1.2, 0.6, 2 * sz)
					S.fly(drop, from, from - UP * 0.6, 0.5, 0)
				end
			end },
			-- CRUNCH! la punta sparisce e il resto va in cubetti
			{ 1.8, function()
				if not u.alive then
					return
				end
				st.tipOn = false
				S.fly(tip, tip.Position, tip.Position + d * 6 + UP * 3, 0.35, 2, function()
					S.remove(tip)
				end, 1)
				S.show("label", P + UP * 8, { tx = "CRUNCH!", c = WHITE, size = 1.3 })
				S.show("props", P + UP * 3, { c = c, n = 10, mode = "cube" })
				S.hit(u, P, 3.6, 7 * k, { knock = 28, up = 14, fx = item.fx, bag = w })
				S.remove(block)
				st.shake = 0
				-- lo stecco resta un attimo e cade
				local scf = stick.CFrame
				S.anim(0.4, function(a)
					if stick.Parent then
						stick.CFrame = scf * CFrame.new(0, -0.5 * a, 0) * CFrame.Angles(0, 0, a * 1.4)
					end
				end, function()
					S.fade(stick, 0.4)
				end)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 or G.now() < (w.iceBusy or 0) then
				return
			end
			popsicle(ps, item, w)
		end,
	}
end
