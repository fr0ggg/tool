-- DADO A VENTI FACCE (stella O, throw): il dado che rimbalza due volte e confonde parte come sempre. Al
-- primo lancio e poi ogni tre, sopra il nemico compare un DADONE da venti facce che gira, mentre i numeri
-- scorrono "7... 13... 4...". Cade (il cerchio avvisa) e... esce "1": "UNO?! NON VALE, RITIRO!". Il dado
-- fa una piccola botta, poi si ritira da solo: risale vorticando e ripiomba giu' sul nuovo cerchio.
-- "VENTI!": si spacca nelle sue venti facce come coriandoli di plastica e chi c'e' sotto va in tilt.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(255, 210, 60)
	local GREY = Color3.fromRGB(190, 190, 200)

	local function twist(rec, u, item, spot)
		local k = S.mul(item)
		local cR = item.colors[1] or Color3.fromRGB(220, 40, 50)
		local cG = item.colors[2] or GOLD
		local c = G.fxColor(item.fx, cG)
		local e = S.enemy(u, 55)
		local P = S.ground(e and G.pos(e) or spot)
		local h = math.clamp(2.6 * (item.size or 1), 2, 4)
		local die = S.model(item, { height = h })
		S.remove(die, 2.8)
		local top = P + UP * 10
		S.place(die, CFrame.new(top))
		local st = { spin = 14, on = true }
		S.loop(function(dt, t)
			if not (st.on and die.Parent) then
				return false
			end
			if st.spin > 0 then
				S.place(die, CFrame.new(S.cf(die).Position) * CFrame.Angles(t * st.spin, t * st.spin * 0.7, 0))
			end
			return S.alive(rec)
		end, 2.8)
		local nums = { "7", "13", "4", "19" }
		for i = 1, 4 do
			G.after((i - 1) * 0.15, function()
				S.show("label", top + UP * 3, { tx = nums[i], c = GREY, size = 0.6 })
			end, "d20 numeri")
		end
		local lock = P
		local function slam(at, warnAt, dmg, onLand)
			G.after(warnAt, function()
				if not S.alive(rec) then
					return
				end
				local t2 = S.enemy(u, 55)
				lock = S.ground(t2 and G.pos(t2) or lock)
				S.warn(lock, 3.5, at - warnAt, c)
			end, "d20 avviso")
			G.after(at - 0.25, function()
				if not (die.Parent and S.alive(rec)) then
					return
				end
				st.spin = 0
				local from = S.cf(die).Position
				local to = lock + UP * (h * 0.5)
				S.anim(0.25, function(a)
					if die.Parent then
						S.place(die, CFrame.new(from:Lerp(to, a * a)))
					end
				end, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.fx("thud", { pos = lock, r = 2.5 })
					S.hit(u, lock, 3.5, dmg * k, { knock = 15, fx = item.fx, bag = rec })
					onLand()
				end)
			end, "d20 cade")
		end
		slam(1.0, 0.4, 3, function()
			S.show("label", lock + UP * 5, { tx = "1", c = GREY, size = 1.2 })
			S.say(die, "UNO?! NON VALE, RITIRO!", cR, 0.8)
			-- si ritira da solo: risale vorticando
			local from = S.cf(die).Position
			S.anim(0.4, function(a)
				if die.Parent then
					S.place(die, CFrame.new(from + UP * 8 * S.ease.out(a)) * CFrame.Angles(a * 12, a * 9, 0))
				end
			end)
		end)
		slam(1.95, 1.35, 9, function()
			st.on = false
			S.show("label", lock + UP * 6, { tx = "VENTI!", c = cG, size = 1.5 })
			S.show("props", lock + UP * 2, { mode = "wedge", c = cR, c2 = cG, n = 20, size = 0.6 })
			S.show("glyphs", lock + UP * 3, { tx = "20", c = cG, n = 8, mode = "burst" })
			S.shake(lock, 1.5)
			local _, list = S.hit(u, lock, 4, 0, { knock = 30, up = 10, bag = rec })
			for i = 1, #list do
				S.status(list[i].u, "confuse", 1.5)
			end
			S.remove(die)
		end)
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 3
			rec.expires = G.now() + 3
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			S.base(u, item, { pos = spot }, rec.ps)
			local ps = rec.ps or {}
			ps.d20Throws = (ps.d20Throws or 0) + 1
			if ps.d20Throws % 3 ~= 1 then
				return
			end
			G.after(0.2, function()
				if S.alive(rec) and u.alive then
					twist(rec, u, item, spot)
				end
			end, "dado_venti")
		end,
	}
end
