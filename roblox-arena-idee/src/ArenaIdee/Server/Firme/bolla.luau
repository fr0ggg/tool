-- BOLLA (stella D, sparo): le bolle normali restano. Al primo colpo e poi ogni 8 ti avvolge una
-- BOLLA-SCUDO iridescente che para un po' di colpi: a ogni colpo ondeggia tutta ("BOING!"). Dopo
-- qualche secondo (o quando si rompe) fa "POP!" e si divide in tante bollicine che cercano i nemici:
-- sotto ognuno si accende un cerchio, le bollicine ci arrivano a zig zag e scoppiano in schizzi di
-- sapone che fanno scivolare.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SOAP = Color3.fromRGB(150, 220, 255)
	local PINK = Color3.fromRGB(255, 170, 220)

	local function burst(u, item, w, center)
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[1] or SOAP)
		S.show("label", center + UP * 3, { tx = "POP!", c = c, size = 1.4 })
		S.show("ring", center, { c = c, r = 6 })
		local list = S.targets(u.team, center, 28)
		if #list == 0 then
			return
		end
		local n = 5 + math.min(3, (item.count or 1) - 1)
		for i = 1, n do
			local t = list[(i - 1) % #list + 1].u
			local ang = i * 2.4
			local p = S.ground(G.pos(t) + Vector3.new(math.cos(ang), 0, math.sin(ang)) * ((i <= #list) and 0 or 1.5))
			local delay = 0.9 + (i - 1) * 0.12
			S.warn(p, 2.2, delay, c)
			local b = S.part({ shape = "Ball", size = Vector3.new(1.2, 1.2, 1.2), color = (i % 2 == 0) and PINK or c, mat = "Glass", transp = 0.4, life = delay + 0.3 })
			local from = center + UP * 2 + Vector3.new(math.cos(ang), 0, math.sin(ang)) * 2
			local side = Vector3.new(-math.sin(ang), 0, math.cos(ang))
			S.anim(delay, function(a)
				if b.Parent then
					b.CFrame = CFrame.new(from:Lerp(p + UP, a) + UP * math.sin(a * math.pi) * 3 + side * math.sin(a * 12) * 1.2 * (1 - a))
				end
			end, function()
				S.remove(b)
				if u.alive then
					S.hit(u, p, 2.2, 3 * k, { knock = 14, slow = 1.2, fx = item.fx, bag = w })
					S.show("props", p, { mode = "ball", c = c, c2 = PINK, n = 5, r = 3, size = 0.35 })
				end
			end)
		end
	end

	local function shield(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) or w.bubbleOn or (u.shield and u.shield.t > G.now()) then
			return false
		end
		w.bubbleOn = true
		local c = G.fxColor(item.fx, item.colors[1] or SOAP)
		local done = false
		local sh = { t = G.now() + 3.2, hp = 18 * S.mul(item), mode = "all" }
		u.shield = sh
		local ball = S.part({ shape = "Ball", size = Vector3.new(7, 7, 7), color = c, mat = "Glass", transp = 0.7, life = 4 })
		S.say(u.model, "BLUB!", c, 0.8)
		local lastHp = sh.hp
		local wob = 0
		local function finish()
			if done then
				return
			end
			done = true
			w.bubbleOn = nil
			if u.shield == sh then
				u.shield = nil
			end
			local center = ball.Parent and ball.Position or G.pos(u)
			S.remove(ball)
			if u.alive then
				burst(u, item, w, center)
			end
		end
		S.loop(function(dt, t)
			if done then
				return false
			end
			if not (u.alive and u.root and ball.Parent) or G.now() > sh.t or sh.hp <= 0 then
				finish()
				return false
			end
			if sh.hp < lastHp then
				lastHp = sh.hp
				wob = 1
				S.show("label", ball.Position + UP * 4, { tx = "BOING!", c = PINK })
			end
			wob = math.max(0, wob - dt * 1.5)
			local s = 7 + math.sin(t * 4) * 0.25 + math.sin(t * 25) * wob * 1.2
			ball.Size = Vector3.new(s, s * (1 - wob * 0.1), s)
			ball.CFrame = CFrame.new(u.root.Position)
			ball.Color = c:Lerp(PINK, 0.5 + math.sin(t * 3) * 0.5)
			return true
		end, 4)
		return true
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if w and (w.n or 1) % 8 == 1 then
				shield(ps, item, w)
			end
		end,
	}
end
