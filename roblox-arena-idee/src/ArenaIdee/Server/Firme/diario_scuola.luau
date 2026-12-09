-- DIARIO (stella G, scudo): il muro di pagine davanti a te resta. In piu' il diario vola sopra il
-- nemico, si spalanca sfogliando le pagine e sotto di lui si accende il cerchio rosso: "NOTA!", un
-- timbro rosso enorme gli piomba in testa. Poi il diario cala e si richiude di colpo su di lui, "SBAM!",
-- e gli adesivi a stella schizzano fuori e gli restano appiccicati addosso (rallentato).
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(230, 30, 40)
	local PAPER = Color3.fromRGB(250, 248, 235)

	local function note(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local c1 = item.colors[1] or Color3.fromRGB(240, 60, 170)
		local c2 = item.colors[2] or Color3.fromRGB(255, 220, 60)
		local c3 = item.colors[3] or Color3.fromRGB(110, 200, 255)
		local cr = G.fxColor(item.fx, RED)
		local P = S.ground(G.pos(e))
		local dd = G.flatDir(G.pos(u), P)
		local hover = 8
		local start = G.pos(u) + UP * 4
		local cover = S.part({ size = Vector3.new(3.4, 0.3, 4.4), color = c1, life = 3 })
		local pages = S.part({ size = Vector3.new(3.1, 0.6, 4.1), color = PAPER, life = 3 })
		local lid = S.lid(cover, { size = Vector3.new(3.4, 0.3, 4.4), pos = Vector3.new(0, 0.75, 0), hinge = Vector3.new(-1.7, 0, 0), axis = "z", color = c1 })
		local at = start
		S.loop(function(dt, t)
			if not cover.Parent then
				return false
			end
			local cf = S.face(at, dd)
			cover.CFrame = cf
			pages.CFrame = cf * CFrame.new(0, 0.45, 0)
			return t < 3
		end, 3.1)
		S.say(cover, "IL MIO DIARIO!", c1, 0.7)
		S.anim(0.5, function(a)
			at = start:Lerp(P + UP * hover, S.ease.out(a)) + UP * (5 * a * (1 - a))
		end)
		S.warn(P, 4.5, 1.1, cr)
		S.seq({
			{ 0.5, function()
				lid:open(0.3, 120)
				S.show("props", P + UP * hover, { c = PAPER, mode = "wedge", n = 6 })
				S.say(cover, "NOTA!", cr, 0.7)
			end },
			{ 0.85, function()
				if not u.alive then
					return
				end
				local stamp = S.part({ size = Vector3.new(3.2, 1.2, 2.2), color = cr, neon = true, life = 1.5 })
				S.fly(stamp, P + UP * (hover - 1), P + UP * 0.6, 0.25, 0, function()
					if not (u.alive and stamp.Parent) then
						return
					end
					S.show("label", P + UP * 5, { tx = "NOTA!", c = cr, size = 1.2 })
					S.fx("thud", { pos = P, r = 3 })
					S.hit(u, P, 4.5, 6 * k, { knock = 8, fx = item.fx, bag = bag })
					S.fade(stamp, 0.5)
				end)
				S.warn(P, 4, 0.9, c2)
			end },
			-- il diario cala e si richiude sul nemico
			{ 1.3, function()
				if not cover.Parent then
					return
				end
				S.anim(0.4, function(a)
					at = P + UP * (hover - 6.5 * a * a)
				end, function()
					lid:close(0.12)
				end)
			end },
			{ 1.85, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 6, { tx = "SBAM!", c = c1, size = 1.3 })
				S.shake(P, 1)
				local _, list = S.hit(u, P, 4, 6 * k, { knock = 20, up = 15, slow = 2, fx = item.fx, bag = bag })
				local tgt = list and list[1] and list[1].u
				local sc = { c1, c2, c3, c2, c1 }
				for i = 1, 5 do
					local st = S.part({ size = Vector3.new(0.9, 0.9, 0.12), color = sc[i], neon = true, life = 2.2 })
					local a = i * 1.26
					local to = (tgt and tgt.alive) and G.pos(tgt) + Vector3.new(math.cos(a), math.sin(a) * 0.8, math.sin(a)) * 1.2 or P + Vector3.new(math.cos(a) * 3, 0.2, math.sin(a) * 3)
					S.fly(st, P + UP * 2, to, 0.35, 4, function()
						S.fade(st, 1.4)
					end, 1)
				end
				S.show("sparkle", P + UP * 2, { c = c2, n = 10 })
			end },
			{ 2.4, function()
				S.fade(cover, 0.4)
				S.fade(pages, 0.4)
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			note(ps, item)
		end,
	}
end
