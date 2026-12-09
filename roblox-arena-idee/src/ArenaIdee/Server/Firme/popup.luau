-- POP UP (stella G, trappola): le finestre nascoste si piazzano come sempre. In piu' davanti al nemico
-- salta fuori una finestrella e sopra arriva una FRECCIA DEL MOUSE gigante che gira cercando la crocetta
-- ("DOV'E' LA X?"). La trova, si ferma (cerchio a terra) e "CLICK!": schiaccia giu' chi c'e' sotto.
-- Ma subito si apre "SEI SICURO?" e la freccia clicca di nuovo, lasciandolo confuso.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WHITE = Color3.fromRGB(250, 250, 250)
	local BLUE = Color3.fromRGB(70, 140, 240)
	local RED = Color3.fromRGB(230, 50, 50)
	local BLACK = Color3.fromRGB(25, 25, 30)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 5
			rec.expires = G.now() + 5
			if not (u and u.alive and u.root) then
				return
			end
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cw = item.colors[1] or WHITE
			local cb = item.colors[2] or BLUE
			local fxc = G.fxColor(item.fx, cb)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 45)
				if not e then
					return
				end
				local fd = G.flatDir(G.pos(e), G.pos(u))
				if fd.Magnitude < 0.01 then
					fd = Vector3.new(0, 0, 1)
				end
				-- la finestrella: pannello, barra blu, crocetta rossa
				local win = S.part({ size = Vector3.new(4, 2.6, 0.2), color = cw, life = 3.2 })
				local bar = S.part({ size = Vector3.new(4, 0.6, 0.25), color = cb, neon = true, life = 3.2 })
				local x = S.part({ size = Vector3.new(0.5, 0.5, 0.3), color = RED, neon = true, life = 3.2 })
				-- la freccia: punta a cuneo e manico
				local tip = S.part({ shape = "Wedge", size = Vector3.new(0.5, 2.4, 2), color = WHITE, life = 3.2 })
				local stick = S.part({ size = Vector3.new(0.5, 1.6, 0.7), color = BLACK, life = 3.2 })
				local mode, P, cy, t0 = "seek", nil, 0, G.now()
				local winAt = G.pos(e)
				S.loop(function()
					local t = G.now() - t0
					if not (S.alive(rec) and tip.Parent) or t > 3 then
						return false
					end
					if mode == "seek" and e.alive then
						winAt = G.pos(e)
					end
					local wc = CFrame.lookAt(winAt + UP * 1.5 + fd * 2.5, winAt + UP * 1.5 + fd * 6)
					if win.Parent then
						win.CFrame = wc
						bar.CFrame = wc * CFrame.new(0, 1.3, 0)
						x.CFrame = wc * CFrame.new(1.65, 1.3, -0.05)
					end
					local aimAt = (P or winAt) + UP * cy
					if mode == "seek" then
						aimAt = winAt + Vector3.new(math.cos(t * 7) * 3, 6 + math.sin(t * 5), math.sin(t * 7) * 3)
					end
					local cf = CFrame.new(aimAt + UP * 1.2) * CFrame.Angles(0, t * 0.5, math.rad(-20))
					tip.CFrame = cf
					stick.CFrame = cf * CFrame.new(0, 1.6, 0.4) * CFrame.Angles(math.rad(-25), 0, 0)
					return true
				end, 3.2)
				S.say(winAt + UP * 7, "DOV'E' LA X?", cb, 0.8)
				local function click(at, dmg, word, conf)
					S.anim(0.12, function(a)
						cy = 5 * (1 - a)
					end)
					G.after(0.12, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("label", at + UP * 4, { tx = word, c = cb, size = 1.2 })
						S.show("ring", at, { c = fxc, r = 4, n = 1 })
						local stun = 0.7
						if conf then
							stun = nil
						end
						local n, list = S.hit(u, at, 4, dmg * k, { knock = 20, stun = stun, fx = item.fx, bag = rec })
						if conf then
							for i = 1, #list do
								S.status(list[i].u, "confuse", 1.6, 1, u)
							end
						end
						S.anim(0.25, function(a)
							cy = 5 * a
						end)
					end, "popup click")
				end
				S.seq({
					{ 0.9, function()
						mode = "lock"
						P = S.ground(winAt)
						cy = 5
						S.warn(P, 4, 0.65, fxc)
						S.say(tip, "TROVATA!", cb, 0.5)
					end },
					{ 1.55, function()
						if P then
							click(P, 9, "CLICK!", false)
						end
					end },
					{ 1.9, function()
						if not (S.alive(rec) and P) then
							return
						end
						S.show("bubble", P + UP * 3, { tx = "SEI SICURO?", c = cb })
						S.warn(P, 4, 0.6, RED)
					end },
					{ 2.5, function()
						if P then
							click(P, 5, "CLICK CLICK!", true)
						end
					end },
					{ 2.9, function()
						for _, p in ipairs({ win, bar, x, tip, stick }) do
							S.fade(p, 0.25)
						end
					end },
				})
			end, "popup freccia")
		end,
	}
end
