-- CARRELLO DELLA SPESA (stella D, lancio): il carrello appare davanti a te e scalpita "SPESA VELOCE!".
-- Per terra si accende la corsia fino al nemico e oltre (scia + cerchio alla fine, 0,8 s), poi parte
-- a tutta velocita': chi viene preso cade DENTRO il carrello e viaggia con lui. In fondo alla corsia il
-- carrello si ribalta "CRASH!": i passeggeri rotolano via tra uova e banane, storditi e lenti.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local EGG = Color3.fromRGB(250, 245, 230)
	local BANANA = Color3.fromRGB(255, 220, 60)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 6
			rec.expires = G.now() + 6
			if not (u and u.alive) then
				return
			end
			local k = S.mul(item)
			local c = G.fxColor(item.fx, item.colors[2] or Color3.fromRGB(230, 60, 60))
			local cart = S.model(item, { height = 3.2 * math.max(1, math.sqrt(item.size or 1)) })
			S.remove(cart, 5.5)
			local start = S.ground(G.pos(u) + dir * 4)
			S.place(cart, S.face(start, dir))
			S.say(cart, "SPESA VELOCE!", c, 0.9)
			G.after(0.3, function()
				if not (S.alive(rec) and u.alive and cart.Parent) then
					return
				end
				local t = S.enemy(u, 50)
				local goal = t and S.ground(G.pos(t)) or S.ground(start + dir * 20)
				local fwd = G.flatDir(start, goal)
				local finish = S.ground(goal + fwd * 8)
				S.place(cart, S.face(start, fwd))
				S.fx("line", { from = start + UP * 0.3, to = finish + UP * 0.3, c = c, w = 0.5 })
				S.warn(goal, 3, 0.8, c)
				S.warn(finish, 5, 1.6, c)
				local riders, seen = {}, {}
				S.seq({
					{ 0.8, function()
						if not (S.alive(rec) and cart.Parent) then
							return
						end
						local prev = start + UP * 2
						S.anim(0.8, function(a)
							if not cart.Parent then
								return
							end
							local p = S.ground(start:Lerp(finish, a))
							S.place(cart, S.face(p, fwd) * CFrame.Angles(math.sin(a * 40) * 0.04, 0, 0))
							local q = p + UP * 2
							local got = S.sweep(u, prev, q, 2.5, 8 * k, { knock = 1, fx = item.fx, bag = rec }, seen)
							for i = 1, #got do
								riders[#riders + 1] = got[i]
								S.ride(got[i], cart, 1.2)
								S.say(G.pos(got[i]) + UP * 3, "EHI! FATEMI SCENDERE!", Color3.new(1, 1, 1), 1)
							end
							prev = q
						end)
					end },
					{ 1.65, function()
						if not (S.alive(rec) and u.alive and cart.Parent) then
							return
						end
						-- si ribalta
						local base = S.cf(cart)
						S.anim(0.3, function(a)
							if cart.Parent then
								S.place(cart, base * CFrame.Angles(0, 0, a * 1.7))
							end
						end)
						for i = 1, #riders do
							local o = riders[i]
							S.unride(o)
							if o.alive then
								G.knock(o, fwd * 50 + UP * 30)
								S.status(o, "slow", 1.5, 0.5, u)
							end
						end
						S.hit(u, finish, 5, 10 * k, { knock = 50, stun = 0.6, fx = item.fx, bag = rec })
						S.show("label", finish + UP * 5, { tx = "CRASH!", c = c })
						S.show("props", finish + UP * 2, { mode = "ball", c = EGG, n = 8, size = 0.5 })
						S.show("props", finish + UP * 2, { mode = "cyl", c = BANANA, n = 5, size = 0.6 })
						S.shake(finish, 1.5)
					end },
					{ 3.5, function()
						if cart.Parent then
							S.fade(cart, 0.8)
						end
					end },
				})
			end, "carrello")
		end,
	}
end
