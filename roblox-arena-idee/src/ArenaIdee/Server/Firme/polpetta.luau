-- POLPETTA (stella F, arma da lancio): i lanci normali restano. Al primo lancio e poi ogni quarto tiri una
-- polpetta APPENA FATTA, fumante di sugo: atterra vicino al nemico e il profumino richiama tutti quelli
-- attorno, che si avvicinano annusando "SNIFF SNIFF..." mentre si accende il cerchio rosso (l'avviso).
-- Poi "SPLOF!": la polpetta scoppia in una pioggia di sugo che scotta e lascia tutti lenti e appiccicosi.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local MEAT = Color3.fromRGB(120, 70, 40)
	local SAUCE = Color3.fromRGB(200, 40, 25)
	local STEAM = Color3.fromRGB(245, 245, 245)

	local function meatball(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[2] or SAUCE)
		local aim = S.aim(u, ps.aim, 45)
		local foe = G.nearestEnemy(u.team, aim, 14) or S.enemy(u, 40)
		local land
		if foe then
			-- cade un passo davanti al nemico: il profumo fa il resto
			land = S.ground(G.pos(foe) + G.flatDir(G.pos(foe), G.pos(u)) * 2)
		else
			land = S.front(u, 16, ps.aim)
		end
		local R = math.clamp(4.5 * (item.size or 1), 4, 7)
		item.ready = math.max(item.ready or 0, G.now() + 2)
		S.say(u.model, "APPENA FATTA!", c, 0.8)
		local ball = S.part({ shape = "Ball", size = Vector3.new(1.8, 1.8, 1.8), color = item.colors[1] or MEAT, mat = "Sand", life = 2.2 })
		local drip = S.part({ shape = "Ball", size = Vector3.new(1, 0.5, 1), color = c, mat = "Glass", life = 2.2 })
		local from = u.root.Position + UP * 2
		S.anim(0.55, function(a)
			if ball.Parent then
				local p = from:Lerp(land + UP * 0.9, a) + UP * (8 * 4 * a * (1 - a))
				ball.CFrame = CFrame.new(p) * CFrame.Angles(a * 9, a * 4, 0)
				drip.CFrame = CFrame.new(p + UP * 0.7)
			end
		end)
		S.seq({
			{ 0.55, function()
				if not u.alive then
					return
				end
				S.fx("thud", { pos = land, r = 2 })
				S.warn(land, R, 1, c)
				S.say(ball, "SNIFF SNIFF...", STEAM, 1)
				S.show("smoke", land + UP * 2, { c = STEAM, n = 6 })
				-- il profumino: chi e' vicino viene richiamato verso la polpetta
				local list = S.targets(u.team, land, 13)
				for i = 1, math.min(#list, 4) do
					local o = list[i].u
					S.status(o, "charm", 0.7, 1, u)
					G.knock(o, G.flatDir(G.pos(o), land) * 28 + UP * 4)
					S.show("glyphs", o, { tx = "~", c = STEAM, n = 3, mode = "rise", dur = 0.8 })
				end
				-- la polpetta sobbolle
				S.anim(1, function(a)
					if ball.Parent then
						local s = 1.8 * (1 + 0.15 * math.sin(a * 30) + a * 0.4)
						ball.Size = Vector3.new(s, s, s)
					end
				end)
			end },
			{ 1.55, function()
				S.remove(ball)
				S.remove(drip)
				if not u.alive then
					return
				end
				S.show("label", land + UP * 4, { tx = "SPLOF!", c = c, size = 1.3 })
				S.fx("blast", { pos = land + UP, r = R, c = c })
				S.show("props", land + UP, { c = c, n = 8, mode = "ball" })
				S.part({ shape = "Cylinder", size = Vector3.new(0.1, R * 2, R * 2), cf = CFrame.new(land + UP * 0.06) * CFrame.Angles(0, 0, math.pi / 2), color = SAUCE, mat = "Glass", transp = 0.25, life = 2.5 })
				local n, list = S.hit(u, land, R, 10 * k, { knock = 35, up = 10, slow = 2, fx = item.fx, bag = w })
				for i = 1, math.min(#list, 3) do
					S.show("tint", list[i].u, { c = SAUCE, dur = 1.5 })
				end
				if n == 0 then
					S.show("label", land + UP * 2, { tx = "CHE SPRECO...", c = c, size = 0.7 })
				end
			end },
		})
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 then
				return false
			end
			return meatball(ps, item, w)
		end,
	}
end
